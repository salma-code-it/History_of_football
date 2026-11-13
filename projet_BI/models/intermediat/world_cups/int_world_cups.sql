-- int_world_cups : 1 ligne = 1 édition, avec des noms d'équipes alignés sur results
with world_cups as (

    select * from {{ ref('stg_world_cups') }}

),

-- 1) Différences de convention de nommage entre WorldCups et results
manual_map as (

    select * from (
        values
            ('Germany FR',     'Germany'),
            ('Germany DR',     'German DR'),
            ('Korea Republic', 'South Korea'),
            ('Korea DPR',      'North Korea'),
            ('IR Iran',        'Iran'),
            ('USA',            'United States'),
            ('China PR',       'China'),
            ('Côte d''Ivoire', 'Ivory Coast')
    ) as t(source_name, standard_name)

),

-- 2) Anciens noms (Soviet Union, Zaire, Serbia and Montenegro...) via former_names.
--    Aucun ancien nom n'apparaît dans results : on les convertit donc vers le nom actuel.
name_map as (

    select source_name, standard_name from manual_map

    union all

    select former_name as source_name, current_name as standard_name
    from {{ ref('stg_former_names') }}
    where former_name not in (select source_name from manual_map)

),

resolved as (

    select
        wc.*,
        coalesce(w.standard_name, wc.winner)       as champion_team,
        coalesce(r.standard_name, wc.runner_up)    as runner_up_team,
        coalesce(t.standard_name, wc.third_place)  as third_place_team,
        coalesce(f.standard_name, wc.fourth_place) as fourth_place_team

    from world_cups wc
    left join name_map w on wc.winner       = w.source_name
    left join name_map r on wc.runner_up    = r.source_name
    left join name_map t on wc.third_place  = t.source_name
    left join name_map f on wc.fourth_place = f.source_name

)

select
    world_cup_id,
    world_cup_year,
    cast(floor(world_cup_year / 10) * 10 as integer)                  as world_cup_decade,
    row_number() over (order by world_cup_year)                       as edition_number,
    host_country,
    host_country || ' ' || cast(world_cup_year as varchar)            as edition_label,

    winner                                                            as champion_source_name,
    champion_team,
    runner_up_team,
    third_place_team,
    fourth_place_team,

    goals_scored,
    qualified_teams,
    matches_played,
    attendance,

    round(goals_scored * 1.0 / nullif(matches_played, 0), 2)          as goals_per_match,
    round(attendance * 1.0 / nullif(matches_played, 0), 0)            as attendance_per_match

from resolved

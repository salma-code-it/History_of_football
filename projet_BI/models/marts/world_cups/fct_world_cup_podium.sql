-- grain : une édition x un rang du podium
with wc as (select * from {{ ref('int_world_cups') }}),

podium as (
    select world_cup_year, 1 as position_number, 'Champion'     as position_name, champion_team     as team_name from wc
    union all
    select world_cup_year, 2, 'Runner-up',    runner_up_team    from wc
    union all
    select world_cup_year, 3, 'Third place',  third_place_team  from wc
    union all
    select world_cup_year, 4, 'Fourth place', fourth_place_team from wc
)

select
    {{ dbt_utils.generate_surrogate_key(['p.world_cup_year', 'p.position_number']) }} as podium_key,
    {{ dbt_utils.generate_surrogate_key(['p.world_cup_year']) }}                      as world_cup_key,
    t.team_key,
    p.position_number,
    p.position_name,
    (p.position_number = 1)                                                           as is_champion
from podium p
left join {{ ref('dim_team') }} t on p.team_name = t.team_name
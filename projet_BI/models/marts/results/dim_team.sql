with all_teams as (
    select home_team as team_name from {{ ref('int_match_results') }}
    union
    select away_team as team_name from {{ ref('int_match_results') }}
),

history as (
    select team, nb_former_names, former_names
    from {{ ref('int_team_name_history') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['t.team_name']) }} as team_key,
    t.team_name,
    coalesce(h.nb_former_names, 0)                          as nb_former_names,
    coalesce(h.nb_former_names, 0) > 0                      as has_former_names,
    h.former_names
from all_teams t
left join history h
    on t.team_name = h.team
where t.team_name is not null
with all_teams as (
    select home_team as team_name from {{ ref('int_match_results') }}
    union
    select away_team as team_name from {{ ref('int_match_results') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['team_name']) }} as team_key,
    team_name
from all_teams
where team_name is not null

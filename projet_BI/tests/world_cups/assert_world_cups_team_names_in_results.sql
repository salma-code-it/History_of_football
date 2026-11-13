{{ config(severity='warn') }}
-- Avertit pour chaque nom d'équipe de WorldCups absent de results (après alignement)
with names as (
    select edition_label, 'champion' as role, champion_team as team from {{ ref('int_world_cups') }}
    union all
    select edition_label, 'runner_up', runner_up_team from {{ ref('int_world_cups') }}
    union all
    select edition_label, 'third_place', third_place_team from {{ ref('int_world_cups') }}
    union all
    select edition_label, 'fourth_place', fourth_place_team from {{ ref('int_world_cups') }}
)
select n.*
from names n
left join {{ ref('dim_team') }} d on n.team = d.team_name
where n.team is not null
  and d.team_key is null

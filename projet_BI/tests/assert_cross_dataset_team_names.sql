{{ config(severity='warn') }}
-- Équipes utilisées dans shootouts, world cups et former_names mais absentes de results
with results_teams as (
    select home_team as team from {{ ref('int_match_results') }}
    union select away_team from {{ ref('int_match_results') }}
),

used as (
    select 'shootouts' as source, home_team as team from {{ ref('stg_shootouts') }}
    union select 'shootouts', away_team from {{ ref('stg_shootouts') }}
    union select 'world_cups', champion_team from {{ ref('int_world_cups') }}
    union select 'world_cups', runner_up_team from {{ ref('int_world_cups') }}
    union select 'world_cups', third_place_team from {{ ref('int_world_cups') }}
    union select 'world_cups', fourth_place_team from {{ ref('int_world_cups') }}
    union select 'former_names', team from {{ ref('int_team_name_history') }}
)

select u.source, u.team
from used u
left join results_teams r on r.team = u.team
where u.team is not null and r.team is null
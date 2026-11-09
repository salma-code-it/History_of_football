{{ config(severity='warn') }}
with stg as (select * from {{ ref('stg_goalscorers') }}),

goal_teams as (
    select home_team as team from stg
    union select away_team from stg
    union select team from stg
),

result_teams as (
    select home_team as team from {{ ref('int_match_results') }}
    union select away_team from {{ ref('int_match_results') }}
)

select team from goal_teams
except
select team from result_teams
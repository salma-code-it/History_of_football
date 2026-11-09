with c as (
    select
        (select count(*) from {{ ref('int_match_results') }}) as int_matches,
        (select count(*) from {{ ref('fct_matches') }}) as fct_matches,
        (select count(*) from {{ ref('fct_team_match_performance') }}) as fct_team_matches,
        (select count(*) from {{ ref('fct_team_statistics') }}) as fct_teams,
        (select count(*) from {{ ref('dim_team') }}) as dim_teams,
        (select sum(total_goals) from {{ ref('int_match_results') }}) as int_goals,
        (select sum(total_goals) from {{ ref('fct_matches') }}) as fct_goals,
        (select sum(goals_for) from {{ ref('fct_team_match_performance') }}) as team_goals
)
select * from c
where int_matches <> fct_matches
   or fct_team_matches <> 2 * int_matches
   or fct_teams <> dim_teams
   or int_goals <> fct_goals
   or int_goals <> team_goals
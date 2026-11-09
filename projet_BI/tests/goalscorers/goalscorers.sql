with stg as (

    select * from {{ ref('stg_goalscorers') }}

),

missing_values as (
    select 'missing_value' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where match_date is null
       or home_team is null
       or away_team is null
       or team is null
       or own_goal is null
       or penalty is null
),

exact_duplicates as (
    select 'exact_duplicate' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from (
        select *, count(*) over (
            partition by match_date, home_team, away_team, team, scorer, minute, own_goal, penalty
        ) as nb
        from stg
    )
    where nb > 1
      and scorer is not null
      and minute is not null
      and {{ 'true' if var('remove_exact_duplicates', true) else 'false' }}
),

team_not_in_match as (
    select 'team_not_in_match' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where team <> home_team and team <> away_team
),

same_team as (
    select 'same_team' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where lower(home_team) = lower(away_team)
),

future_dates as (
    select 'future_date' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where match_date > current_date
),

invalid_minutes as (
    select 'invalid_minute' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where minute < 1
),
na_markers as (
    select 'na_marker' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
    from stg
    where trim(scorer) in ('', 'NA')
       or trim(team) in ('', 'NA')
)

select * from missing_values
union all
select * from exact_duplicates
union all
select * from team_not_in_match
union all
select * from same_team
union all
select * from future_dates
union all
select * from invalid_minutes
union all
select * from na_markers
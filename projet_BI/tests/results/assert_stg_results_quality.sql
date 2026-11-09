with stg as (select * from {{ ref('stg_results') }}),

issues as (
    select 'missing_value' as test_name, match_key, match_date, home_team, away_team, home_score, away_score
    from stg
    where match_date is null or home_team is null or away_team is null
       or home_score is null or away_score is null
       or tournament is null or city is null or country is null or neutral is null
    union all
    select 'future_date', match_key, match_date, home_team, away_team, home_score, away_score
    from stg where match_date > current_date
    union all
    select 'same_team', match_key, match_date, home_team, away_team, home_score, away_score
    from stg where lower(trim(home_team)) = lower(trim(away_team))
    union all
    select 'negative_score', match_key, match_date, home_team, away_team, home_score, away_score
    from stg where home_score < 0 or away_score < 0
    union all
    select 'extreme_score', match_key, match_date, home_team, away_team, home_score, away_score
    from stg where home_score > 35 or away_score > 35
)

select * from issues
union all
select 'duplicate_match_key', match_key, match_date, home_team, away_team, home_score, away_score
from (
    select *, count(*) over (partition by match_key) as nb from stg
) where nb > 1
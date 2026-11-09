with m as (select * from {{ ref('int_match_results') }})

select 'total_goals_mismatch' as test_name, match_key, match_date, home_team, away_team
from m where total_goals <> home_score + away_score
union all
select 'goal_difference_mismatch', match_key, match_date, home_team, away_team
from m where goal_difference <> home_score - away_score
union all
select 'match_result_mismatch', match_key, match_date, home_team, away_team
from m
where match_result <> case
        when home_score > away_score then 'Home Win'
        when home_score < away_score then 'Away Win'
        else 'Draw' end
union all
select 'result_flags_inconsistent', match_key, match_date, home_team, away_team
from m where home_win_flag + away_win_flag + draw_flag <> 1
union all
select 'year_or_decade_mismatch', match_key, match_date, home_team, away_team
from m
where match_year <> extract(year from match_date)
   or cast(match_decade as bigint) <> cast(floor(match_year / 10) * 10 as bigint)
union all
select 'friendly_stage_inconsistent', match_key, match_date, home_team, away_team
from m where is_friendly <> (tournament_stage = 'Friendly')
union all
select 'row_count_mismatch', cast(null as varchar), cast(null as date),
       cast(null as varchar), cast(null as varchar)
from (
    select (select count(*) from {{ ref('stg_results') }}) as a,
           (select count(*) from m) as b
) where a <> b
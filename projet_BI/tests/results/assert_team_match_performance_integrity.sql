with p as (select * from {{ ref('int_team_match_performance') }}),
m as (select * from {{ ref('int_match_results') }})

select 'not_two_rows_per_match' as test_name, match_key
from p group by match_key having count(*) <> 2
union all
select 'result_not_symmetric', match_key
from p group by match_key
having sum(win_flag) <> sum(loss_flag) or sum(draw_flag) not in (0, 2)
union all
select 'score_mismatch', p.match_key
from p join m using (match_key)
where (p.venue_role = 'Home' and (p.goals_for <> m.home_score or p.goals_against <> m.away_score))
   or (p.venue_role = 'Away' and (p.goals_for <> m.away_score or p.goals_against <> m.home_score))
union all
select 'flags_inconsistent', match_key
from p where win_flag + draw_flag + loss_flag <> 1
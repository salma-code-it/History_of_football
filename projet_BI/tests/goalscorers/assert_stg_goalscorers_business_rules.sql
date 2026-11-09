{{ config(severity='warn') }}
with stg as (select * from {{ ref('stg_goalscorers') }})

select 'own_goal_and_penalty' as test_name, goal_id, match_date, home_team, away_team, team, scorer, minute
from stg where own_goal and penalty
union all
select 'minute_above_130', goal_id, match_date, home_team, away_team, team, scorer, minute
from stg where minute > 130
union all
-- même joueur crédité pour les deux équipes dans le même match (homonyme ou erreur de saisie)
select 'scorer_for_both_teams', s.goal_id, s.match_date, s.home_team, s.away_team, s.team, s.scorer, s.minute
from stg s
where s.scorer is not null and not s.own_goal
  and exists (
      select 1 from stg o
      where o.match_id = s.match_id and o.scorer = s.scorer
        and o.team <> s.team and not o.own_goal
  )
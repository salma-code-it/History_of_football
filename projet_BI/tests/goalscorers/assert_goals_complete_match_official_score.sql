{{ config(severity='warn') }}
-- Match marqué 'Complete' (même total) mais buts répartis différemment du score officiel.
select
    match_key, match_date, home_team, away_team,
    home_score, away_score, goals_credited_home, goals_credited_away
from {{ ref('int_match_goals') }}
where goal_data_status = 'Complete'
  and (home_score <> goals_credited_home or away_score <> goals_credited_away)
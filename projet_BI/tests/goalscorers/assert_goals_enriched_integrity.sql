with stg as (select count(*) as n from {{ ref('stg_goalscorers') }}),
enr as (select * from {{ ref('int_goals_enriched') }})

select 'row_count_mismatch' as test_name, cast(null as varchar) as goal_id,
       'stg=' || s.n || ' enriched=' || (select count(*) from enr) as detail
from stg s where s.n <> (select count(*) from enr)
union all
select 'credited_team_invalid', goal_id, credited_team from enr
where credited_team is null or credited_team not in (home_team, away_team)
union all
select 'link_status_inconsistent', goal_id, match_link_status from enr
where (match_key is null) <> (match_link_status = 'Unmatched')
union all
select 'scoring_side_flags_inconsistent', goal_id, scoring_side from enr
where is_home_team_goal = is_away_team_goal
union all
select 'own_goal_flags_inconsistent', goal_id, goal_type from enr
where (own_goal and is_individual_scorer) or ((goal_type = 'Own goal') <> own_goal)
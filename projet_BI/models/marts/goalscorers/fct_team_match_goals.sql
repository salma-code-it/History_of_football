-- fct_team_match_goals.sql (grain : une équipe par match)
select
    g.team_match_key,
    g.match_key,
    m.date_key,
    m.tournament_key,
    m.location_key,
    {{ dbt_utils.generate_surrogate_key(['g.team']) }}     as team_key,
    {{ dbt_utils.generate_surrogate_key(['g.opponent']) }} as opponent_team_key,
    g.venue_role,
    g.goal_data_status,
    g.result,
    g.official_goals_for,
    g.official_goals_against,
    g.recorded_goals,
    g.own_goals_received,
    g.penalty_goals,
    g.regular_goals,
    g.unknown_type_goals,
    g.distinct_scorers,
    g.goals_without_minute,
    g.goals_after_75,
    g.first_half_goals,
    g.second_half_goals,
    g.first_goal_minute,
    g.last_goal_minute,
    g.official_minus_recorded_goals,
    g.recorded_goal_coverage_percentage
from {{ ref('int_team_goals') }} g
inner join {{ ref('fct_matches') }} m
    on g.match_key = m.match_key
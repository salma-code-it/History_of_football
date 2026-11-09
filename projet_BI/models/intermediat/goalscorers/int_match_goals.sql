WITH matches AS (
    SELECT
        match_key,match_date,match_year,match_decade,
        home_team,away_team,home_score,away_score,
        tournament_name,tournament_category,is_neutral
    FROM {{ ref('int_match_results') }}

),

goals AS (

    SELECT * FROM {{ ref('int_goals_enriched') }}

),

aggregated AS (

    SELECT

        m.match_key,m.match_date,m.match_year,m.match_decade,
        m.home_team,m.away_team,m.home_score,m.away_score,
        m.tournament_name,m.tournament_category,m.is_neutral,

        m.home_score + m.away_score AS official_total_goals,
        -- Total recorded events
        COUNT(g.goal_id) AS goals_total,

        -- Goal types
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Own goal') AS own_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Penalty') AS penalty_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Regular goal') AS regular_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Unknown') AS goals_with_unknown_type,

        -- Data quality
        COUNT(g.goal_id) FILTER (WHERE g.minute IS NULL) AS goals_without_minute,
        COUNT(g.goal_id) FILTER (WHERE g.scorer IS NULL) AS goals_without_scorer,
        COUNT(g.goal_id)FILTER (WHERE g.is_individual_scorer = FALSE)AS goals_not_attributed_to_individual_scorer,
        COUNT(g.goal_id) FILTER (WHERE g.minute IS NOT NULL) AS goals_with_minute,

        -- Credited goals
        COUNT(g.goal_id) FILTER (WHERE g.is_home_team_goal = TRUE) AS goals_credited_home,
        COUNT(g.goal_id) FILTER (WHERE g.is_away_team_goal = TRUE) AS goals_credited_away,
        COUNT(g.goal_id) FILTER (WHERE g.scoring_side = 'Unknown') AS goals_with_unknown_scoring_side,
        -- Match periods
        COUNT(g.goal_id) FILTER (WHERE g.match_half = 'First half') AS first_half_goals,
        COUNT(g.goal_id) FILTER (WHERE g.match_half = 'Second half') AS second_half_goals,
        COUNT(g.goal_id) FILTER (WHERE g.is_after_75 = TRUE) AS goals_after_75,

        -- Fifteen-minute periods
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '01-15') AS goals_01_15,
        COUNT(g.goal_id) FILTER ( WHERE g.goal_period = '16-30') AS goals_16_30,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '31-45') AS goals_31_45,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '46-60') AS goals_46_60,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '61-75') AS goals_61_75,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '76-90') AS goals_76_90,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = '90+') AS goals_90_plus,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = 'Unknown') AS goals_with_unknown_minute_period,
        COUNT(g.goal_id) FILTER (WHERE g.goal_period = 'Invalid') AS goals_with_invalid_minute,

        -- Individual scorers 
        COUNT(DISTINCT g.scorer) FILTER (WHERE g.is_individual_scorer = TRUE) AS distinct_scorers,

        -- Timing
        MIN(g.minute) AS first_goal_minute,
        MAX(g.minute) AS last_goal_minute,
        ROUND(AVG(g.minute), 2) AS avg_goal_minute

    FROM matches m
    LEFT JOIN goals g
        ON m.match_key = g.match_key

    GROUP BY
        m.match_key,m.match_date,m.match_year,m.match_decade,
        m.home_team,m.away_team,m.home_score,m.away_score,
        m.tournament_name,m.tournament_category,m.is_neutral

),
classified AS (
    SELECT *,
    CASE
        WHEN goals_total = 0 AND official_total_goals = 0 THEN 'No goals (0-0)'
        WHEN goals_total = 0 THEN 'No goalscorer data'
        WHEN goals_total > official_total_goals THEN 'Over-recorded'
        WHEN goals_credited_home > home_score
          OR goals_credited_away > away_score THEN 'Score attribution mismatch'
        WHEN goals_total < official_total_goals THEN 'Partial'
        ELSE 'Complete'
    END AS goal_data_status
    FROM aggregated
)
SELECT

    *,


    ROUND(100.0 * goals_credited_home / NULLIF(goals_total, 0), 2) AS home_goals_percentage,
    ROUND(100.0 * goals_credited_away / NULLIF(goals_total, 0), 2) AS away_goals_percentage,
    ROUND(100.0 * penalty_goals / NULLIF(goals_total, 0), 2) AS penalty_goals_percentage,
    ROUND(100.0 * own_goals / NULLIF(goals_total, 0), 2) AS own_goals_percentage,
    ROUND(100.0 * second_half_goals / NULLIF(goals_with_minute, 0), 2) AS second_half_goals_percentage,
    ROUND(100.0 * goals_after_75 / NULLIF(goals_with_minute, 0), 2) AS goals_after_75_percentage,
    ROUND(100.0 * goals_without_scorer / NULLIF(goals_total, 0), 2) AS missing_scorer_percentage,
    ROUND(100.0 * goals_without_minute / NULLIF(goals_total, 0), 2) AS missing_minute_percentage,

    home_score - goals_credited_home AS home_score_minus_recorded_goals,
    away_score - goals_credited_away AS away_score_minus_recorded_goals,
    home_score + away_score - goals_total AS official_goals_minus_recorded_events,
    goals_credited_home + goals_credited_away AS goals_with_known_credited_team,
    goals_total - (goals_credited_home + goals_credited_away) AS goals_without_valid_credited_team,

    CASE
        WHEN goals_credited_home = home_score
         AND goals_credited_away = away_score
        THEN TRUE
        ELSE FALSE
    END AS score_attribution_matches

FROM classified
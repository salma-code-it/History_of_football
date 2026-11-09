WITH team_matches AS (
    SELECT * FROM {{ ref('int_team_match_performance') }}

),

goals AS (

    SELECT * FROM {{ ref('int_goals_enriched') }} WHERE match_key IS NOT NULL

),

aggregated AS (

    SELECT

        tm.match_key,tm.match_date,tm.match_year,tm.match_decade,
        tm.team,tm.opponent,tm.venue_role,

        -- Official result from results.csv
        tm.goals_for AS official_goals_for,
        tm.goals_against AS official_goals_against,
        tm.result,
        tm.win_flag,tm.draw_flag,tm.loss_flag,tm.clean_sheet_flag,

        tm.tournament_name,tm.tournament_category,tm.tournament_stage,tm.is_friendly,tm.is_neutral,

        -- Goals credited to this team
        COUNT(g.goal_id) AS recorded_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Own goal') AS own_goals_received,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Penalty') AS penalty_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Regular goal') AS regular_goals,
        COUNT(g.goal_id) FILTER (WHERE g.goal_type = 'Unknown') AS unknown_type_goals,
        -- Scorers
        COUNT(DISTINCT g.scorer) FILTER (WHERE g.is_individual_scorer = TRUE) AS distinct_scorers,
        -- Timing
        COUNT(g.goal_id) FILTER (WHERE g.minute IS NULL) AS goals_without_minute,
        COUNT(g.goal_id) FILTER (WHERE g.minute >= 75) AS goals_after_75,
        COUNT(g.goal_id) FILTER (WHERE g.match_half = 'First half') AS first_half_goals,
        COUNT(g.goal_id) FILTER (WHERE g.match_half = 'Second half') AS second_half_goals,

        MIN(g.minute) AS first_goal_minute,
        MAX(g.minute) AS last_goal_minute

    FROM team_matches tm

    LEFT JOIN goals g
        ON tm.match_key = g.match_key
       AND tm.team = g.credited_team

    GROUP BY ALL

)

SELECT

    MD5(CONCAT_WS('|', match_key, team)) AS team_match_key,

    *,

    official_goals_for - recorded_goals AS official_minus_recorded_goals,

    CASE
        WHEN official_goals_for = 0 AND recorded_goals = 0 THEN 'Complete'
        WHEN recorded_goals = 0 THEN 'No goalscorer data'
        WHEN recorded_goals = official_goals_for THEN 'Complete'
        WHEN recorded_goals < official_goals_for THEN 'Partial'
        ELSE 'Over-recorded'
    END AS goal_data_status,

    CASE
        WHEN recorded_goals = 0 AND official_goals_for > 0 THEN NULL
        ELSE ROUND(100.0 * recorded_goals / NULLIF(official_goals_for, 0), 2)
    END AS recorded_goal_coverage_percentage

FROM aggregated
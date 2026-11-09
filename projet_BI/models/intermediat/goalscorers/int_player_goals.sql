WITH individual_goals AS (

    SELECT *
    FROM {{ ref('int_goals_enriched') }}
    WHERE scorer IS NOT NULL
      AND is_individual_scorer = TRUE

),

player_stats AS (

    SELECT

        TRIM(scorer) AS scorer,

        COUNT(*) AS total_goals,

        COUNT(*) FILTER (WHERE penalty = TRUE)  AS penalty_goals,
        COUNT(*) FILTER (WHERE penalty = FALSE) AS non_penalty_goals,

        COUNT(DISTINCT match_key) AS matches_scored,
        COUNT(*) FILTER (WHERE match_key IS NULL) AS goals_in_unmatched_matches,

        COUNT(DISTINCT match_year) AS active_years,
        MIN(match_year) AS first_scoring_year,
        MAX(match_year) AS last_scoring_year,

        COUNT(DISTINCT source_team) AS different_teams,

        MIN(minute) AS earliest_goal_minute,
        MAX(minute) AS latest_goal_minute,

        COUNT(*) FILTER (WHERE minute >= 75) AS late_goals,
        COUNT(*) FILTER (WHERE match_half = 'Second half') AS second_half_goals,
        COUNT(*) FILTER (WHERE minute IS NULL) AS goals_without_minute,

        COUNT(*) FILTER (WHERE scoring_side = 'Home') AS goals_credited_home,
        COUNT(*) FILTER (WHERE scoring_side = 'Away') AS goals_credited_away

    FROM individual_goals
    GROUP BY TRIM(scorer)

)

SELECT

    MD5(scorer) AS player_key,

    *,

    ROUND(total_goals * 1.0 / NULLIF(matches_scored, 0), 2) AS goals_per_scoring_match,
    ROUND(100.0 * penalty_goals / NULLIF(total_goals, 0), 2) AS penalty_percentage

FROM player_stats
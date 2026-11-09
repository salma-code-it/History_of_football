WITH results AS (

    SELECT match_date, home_team, away_team FROM {{ ref('int_match_results') }}

)

SELECT

    g.goal_id,
    g.match_id,
    g.match_date,
    g.match_year,
    g.match_decade,
    g.home_team,
    g.away_team,
    g.source_team,
    g.credited_team,
    g.opponent,
    g.scorer,
    g.minute,
    g.own_goal,
    g.penalty,
    g.goal_type,
    g.match_link_status,

    CASE
        WHEN EXISTS (
            SELECT 1 FROM results r
            WHERE r.match_date = g.match_date
              AND r.home_team = g.home_team
              AND r.away_team = g.away_team
        ) THEN 'Ambiguous match in results'

        WHEN EXISTS (
            SELECT 1 FROM results r
            WHERE r.match_date = g.match_date
              AND r.home_team = g.away_team
              AND r.away_team = g.home_team
        ) THEN 'Home/away swapped vs results'

        WHEN EXISTS (
            SELECT 1 FROM results r
            WHERE r.home_team = g.home_team
              AND r.away_team = g.away_team
              AND r.match_date BETWEEN g.match_date - INTERVAL 1 DAY
                                   AND g.match_date + INTERVAL 1 DAY
        ) THEN 'Date mismatch (+/-1 day)'

        ELSE 'Match not found in results'
    END AS unmatched_reason

FROM {{ ref('int_goals_enriched') }} g
WHERE g.match_key IS NULL
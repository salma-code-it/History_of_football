SELECT
    TRY_CAST(TRIM(date) AS DATE) AS match_date,

    TRIM(home_team) AS home_team,
    TRIM(away_team) AS away_team,

    TRY_CAST(TRIM(home_score) AS INTEGER) AS home_score,
    TRY_CAST(TRIM(away_score) AS INTEGER) AS away_score,

    TRIM(tournament) AS tournament,
    TRIM(city) AS city,
    TRIM(country) AS country,

    TRY_CAST(TRIM(neutral) AS BOOLEAN) AS neutral

FROM raw_results

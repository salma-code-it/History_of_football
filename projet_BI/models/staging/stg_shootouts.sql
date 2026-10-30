SELECT
    TRY_CAST(TRIM(date) AS DATE) AS match_date,
    TRIM(home_team) AS home_team,
    TRIM(away_team) AS away_team,
    TRIM(winner) AS winner,
    TRIM(first_shooter) AS first_shooter

FROM raw_shootouts
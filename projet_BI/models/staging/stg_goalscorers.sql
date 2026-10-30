SELECT
    TRY_CAST(TRIM(date) AS DATE) AS match_date,
    TRIM(home_team) AS home_team,
    TRIM(away_team) AS away_team,
    TRIM(team) AS team,
    TRIM(scorer) AS scorer,
    TRIM(minute) AS minute,
    TRY_CAST(TRIM(own_goal) AS BOOLEAN) AS own_goal,
    TRY_CAST(TRIM(penalty) AS BOOLEAN) AS penalty

FROM raw_goalscorers

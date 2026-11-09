{{ config(severity='warn') }}

-- Contrôle qualité des données brutes goalscorers.
-- NA dans scorer et minute est accepté.

WITH raw AS (

    SELECT * FROM {{ source('raw', 'raw_goalscorers') }}

),

issues AS (

    -- Valeurs obligatoires manquantes
    SELECT
        'missing_value' AS test_name,
        *
    FROM raw
    WHERE date IS NULL
       OR NULLIF(TRIM(home_team), '') IS NULL
       OR NULLIF(TRIM(away_team), '') IS NULL
       OR NULLIF(TRIM(team), '') IS NULL
       OR own_goal IS NULL
       OR penalty IS NULL

    UNION ALL

    -- Minute non numérique
    SELECT
        'minute_not_numeric' AS test_name,
        *
    FROM raw
    WHERE NULLIF(TRIM(minute), '') IS NOT NULL
      AND UPPER(TRIM(minute)) <> 'NA'
      AND TRY_CAST(TRIM(minute) AS INTEGER) IS NULL

    UNION ALL

    -- Minute hors limites
    SELECT
        'minute_out_of_range' AS test_name,
        *
    FROM raw
    WHERE TRY_CAST(TRIM(minute) AS INTEGER) < 1
       OR TRY_CAST(TRIM(minute) AS INTEGER) > 130

    UNION ALL

    -- Date future
    SELECT
        'future_date' AS test_name,
        *
    FROM raw
    WHERE TRY_CAST(date AS DATE) > CURRENT_DATE

    UNION ALL

    -- Deux équipes identiques
    SELECT
        'same_team' AS test_name,
        *
    FROM raw
    WHERE LOWER(TRIM(home_team)) = LOWER(TRIM(away_team))

    UNION ALL

    -- Equipe du but différente des équipes du match
    SELECT
        'team_not_in_match' AS test_name,
        *
    FROM raw
    WHERE LOWER(TRIM(team)) <> LOWER(TRIM(home_team))
      AND LOWER(TRIM(team)) <> LOWER(TRIM(away_team))

    UNION ALL

    -- Un but ne peut pas être simultanément penalty et own goal selon les règles retenues dans ce modèle.
    SELECT
        'own_goal_and_penalty' AS test_name,
        *
    FROM raw
    WHERE own_goal = TRUE
      AND penalty = TRUE

),

duplicates AS (

    SELECT
        *,
        COUNT(*) OVER (
            PARTITION BY
                date,
                home_team,
                away_team,
                team,
                scorer,
                minute,
                own_goal,
                penalty
        ) AS duplicate_count

    FROM raw

)

SELECT * FROM issues

UNION ALL

SELECT
    'exact_duplicate' AS test_name,
    date,
    home_team,
    away_team,
    team,
    scorer,
    minute,
    own_goal,
    penalty

FROM duplicates

WHERE duplicate_count > 1
  AND NULLIF(TRIM(scorer), '') IS NOT NULL
  AND UPPER(TRIM(scorer)) <> 'NA'
  AND NULLIF(TRIM(minute), '') IS NOT NULL
  AND UPPER(TRIM(minute)) <> 'NA'
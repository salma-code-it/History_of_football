WITH source AS (
    SELECT *
    FROM {{ source('raw', 'raw_results') }}
),

cleaned AS (
    SELECT
        try_cast(date AS date) AS match_date,
        nullif(trim(home_team), '') AS home_team,
        nullif(trim(away_team), '') AS away_team,
        try_cast(home_score AS integer) AS home_score,
        try_cast(away_score AS integer) AS away_score,
        nullif(trim(tournament), '') AS tournament,
        nullif(trim(city), '') AS city,
        nullif(trim(country), '') AS country,
        try_cast(neutral AS boolean) AS neutral
    FROM source
),

sequenced AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY match_date, home_team, away_team 
            ORDER BY home_score, away_score
        ) AS daily_match_seq
    FROM cleaned
)

SELECT
    -- La clé devient impossible à dupliquer grâce à daily_match_seq
    {{ dbt_utils.generate_surrogate_key([
        'match_date', 
        'home_team', 
        'away_team', 
        'tournament',
        'city',
        'CAST(daily_match_seq AS VARCHAR)' 
    ]) }} AS match_key,

    *
FROM sequenced
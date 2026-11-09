WITH bounds AS (  

    SELECT
        MIN(match_date) AS start_date,
        MAX(match_date) AS end_date
    FROM {{ ref('int_match_results') }}
    WHERE match_date IS NOT NULL

),

calendar AS (

    SELECT
        CAST(UNNEST(generate_series(start_date, end_date, INTERVAL '1' DAY)) AS DATE) AS full_date
    FROM bounds

)

SELECT
    CAST(STRFTIME(full_date, '%Y%m%d') AS INTEGER) AS date_key,
    full_date AS match_date,
    CAST(EXTRACT(YEAR FROM full_date) AS INTEGER) AS year,
    CAST(FLOOR(EXTRACT(YEAR FROM full_date) / 10) * 10 AS INTEGER) AS decade,
    CAST(EXTRACT(QUARTER FROM full_date) AS INTEGER) AS quarter,
    CAST(EXTRACT(MONTH FROM full_date) AS INTEGER) AS month,
    STRFTIME(full_date, '%B') AS month_name,
    CAST(EXTRACT(DAY FROM full_date) AS INTEGER) AS day_of_month,
    CAST(EXTRACT(ISODOW FROM full_date) AS INTEGER) AS day_of_week,
    STRFTIME(full_date, '%A') AS day_name,
    CASE
        WHEN EXTRACT(ISODOW FROM full_date) IN (6, 7) THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM calendar

SELECT
    TRIM(current) AS current_name,
    TRIM(former) AS former_name,
    TRY_CAST(TRIM(start_date) AS DATE) AS start_date,
    TRY_CAST(TRIM(end_date) AS DATE) AS end_date

FROM raw_former_names

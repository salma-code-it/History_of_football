with raw as (

    select * from {{ source('raw', 'raw_results') }}

),
missing_values as (
    select 'missing_value' as test_name, *
    from raw
    where date is null
       or nullif(trim(home_team), '') is null
       or nullif(trim(away_team), '') is null
       or home_score is null
       or away_score is null
       or nullif(trim(tournament), '') is null
       or nullif(trim(city), '') is null
       or nullif(trim(country), '') is null
       or neutral is null
),

exact_duplicates as (
    select 'exact_duplicate' as test_name, date, home_team, away_team, home_score, away_score,
           tournament, city, country, neutral
    from (
        select *, count(*) over (
            partition by date, home_team, away_team, home_score, away_score,
                         tournament, city, country, neutral
        ) as nb
        from raw
    )
    where nb > 1
),

invalid_dates as (
    select 'invalid_date' as test_name, *
    from raw
    where date is not null
      and try_cast(date as date) is null
),

future_dates as (
    select 'future_date' as test_name, *
    from raw
    where try_cast(date as date) > current_date
),

same_team as (
    select 'same_team' as test_name, *
    from raw
    where lower(trim(home_team)) = lower(trim(away_team))
),

negative_scores as (
    select 'negative_score' as test_name, *
    from raw
    where home_score < 0
       or away_score < 0
)

select * from missing_values
union all
select * from exact_duplicates
union all
select * from invalid_dates
union all
select * from future_dates
union all
select * from same_team
union all
select * from negative_scores
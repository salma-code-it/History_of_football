with raw as (select * from {{ source('raw', 'raw_goalscorers') }}),

cleaned as (
    select
        try_cast(date as date) as match_date,
        nullif(trim(home_team), '') as home_team,
        nullif(trim(away_team), '') as away_team,
        nullif(trim(team), '') as team,
        nullif(nullif(trim(scorer), ''), 'NA') as scorer,
        try_cast(trim(minute) as integer) as minute,
        try_cast(own_goal as boolean) as own_goal,
        try_cast(penalty as boolean) as penalty
    from raw
),

numbered as (
    select *, row_number() over (
        partition by match_date, home_team, away_team, team, scorer, minute, own_goal, penalty
    ) as dup_seq
    from cleaned
),

counts as (
    select
        (select count(*) from raw) as raw_rows,
        (select count(*) from {{ ref('stg_goalscorers') }}) as stg_rows,
        (select count(*) from numbered
          where dup_seq > 1 and scorer is not null and minute is not null) as duplicates
)

select *, raw_rows - stg_rows as removed_rows
from counts
where raw_rows - stg_rows <> {{ 'duplicates' if var('remove_exact_duplicates', true) else '0' }}
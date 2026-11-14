-- stg_fifa_ranking : 1 ligne = 1 équipe à 1 date de classement FIFA
with source as (select * from {{ source('raw', 'raw_ranking_fifa_historical') }}),

cleaned as (
    select
        try_cast(rank as integer)                               as source_rank,
        nullif(nullif(trim(country_full), ''), 'NA')            as team,
        nullif(nullif(upper(trim(country_abrv)), ''), 'NA')     as team_code,
        try_cast(total_points as double)                        as total_points,
        try_cast(previous_points as double)                     as previous_points,
        try_cast(rank_change as integer)                        as source_rank_change,
        nullif(nullif(upper(trim(confederation)), ''), 'NA')    as confederation,
       COALESCE(TRY_CAST(CAST(rank_date AS VARCHAR) AS DATE),TRY_STRPTIME(CAST(rank_date AS VARCHAR), '%m/%d/%Y')::DATE) AS ranking_date
    from source
),

numbered as (
    select *, row_number() over (
        partition by team, ranking_date order by total_points desc nulls last
    ) as dup_seq
    from cleaned
),

validated as (
    select * from numbered
    where dup_seq = 1
      and team is not null
      and ranking_date is not null
      and ranking_date <= current_date
      and total_points is not null and total_points >= 0
      and (source_rank is null or source_rank >= 1)
)

select
    md5(concat_ws('|', team, cast(ranking_date as varchar))) as fifa_ranking_id,
    team, team_code, confederation, ranking_date,
    source_rank, total_points, previous_points, source_rank_change
from validated
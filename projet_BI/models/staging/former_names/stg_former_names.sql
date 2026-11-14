-- stg_former_names : 1 ligne = 1 ancien nom d'équipe sur une période
with source as (select * from {{ source('raw', 'raw_former_names') }}),

cleaned as (

    select
        nullif(trim("current"), '')                   as current_name,
        nullif(trim(former), '')                    as former_name,
        try_cast(start_date as date)          as start_date,
        try_cast(end_date as date)            as end_date
    from source

),

numbered as (

    select
        *,
        row_number() over (
            partition by current_name, former_name, start_date, end_date
        ) as dup_seq
    from cleaned

),

deduplicated as (

    select * from numbered
    where dup_seq = 1

),

validated as (

    select * from deduplicated
    where current_name is not null
      and former_name is not null
      and lower(current_name) <> lower(former_name)
      and start_date is not null
      and end_date is not null
      and start_date <= end_date

)

select
    md5(concat_ws('|', current_name, former_name, cast(start_date as varchar))) as former_name_id,
    current_name,
    former_name,
    start_date,
    end_date
from validated

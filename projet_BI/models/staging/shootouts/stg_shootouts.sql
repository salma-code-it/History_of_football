-- stg_shootouts : 1 ligne = 1 séance de tirs au but
with source as (select * from {{ source('raw', 'raw_shootouts') }}),

cleaned as (

    select
        try_cast(date as date)                      as match_date,
        nullif(trim(home_team), '')                 as home_team,
        nullif(trim(away_team), '')                 as away_team,
        nullif(trim(winner), '')                    as winner,
        nullif(trim(first_shooter), '')             as first_shooter   -- vide dans ~60 % des cas : on garde NULL
    from source

),

numbered as (

    select
        *,
        row_number() over (
            partition by match_date, home_team, away_team
            order by winner, first_shooter
        ) as dup_seq
    from cleaned

),

deduplicated as (

    -- Un match ne peut avoir qu'une seule séance de tirs au but
    select * from numbered
    where dup_seq = 1

),

validated as (

    select * from deduplicated
    where match_date is not null
      and match_date <= current_date
      and home_team is not null
      and away_team is not null
      and lower(home_team) <> lower(away_team)
      and winner is not null
      and (winner = home_team or winner = away_team)
      and (first_shooter is null or first_shooter = home_team or first_shooter = away_team)

)

select
    -- Même formule que match_id dans stg_goalscorers : permet de relier les deux tables
    md5(concat_ws('|', cast(match_date as varchar), home_team, away_team)) as shootout_id,
    match_date,
    home_team,
    away_team,
    winner,
    first_shooter
from validated

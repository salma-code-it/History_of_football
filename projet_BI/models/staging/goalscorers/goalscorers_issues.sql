with raw as (
    select * from {{ source('raw', 'raw_goalscorers') }}
),

flagged as (
    select
        *,
       row_number() over (
            partition by date, home_team, away_team, team, scorer, minute, own_goal, penalty
       ) as rn,
       (nullif(nullif(trim(scorer), ''), 'NA') is not null
         and try_cast(trim(minute) as integer) is not null) as is_complete
    from raw
),

issues as (

    select 'doublons_complets_supprimes' as probleme,
           count(*) filter (where rn > 1 and is_complete) as nb
    from flagged

    union all

    select 'lignes_identiques_avec_NA_conservees',
           count(*) filter (where rn > 1 and not is_complete)
    from flagged

    union all

    select 'minute_NA_convertie_en_NULL',
           count(*) filter (where trim(minute) = 'NA')
    from raw

    union all

    select 'scorer_NA_converti_en_NULL',
           count(*) filter (where trim(scorer) = 'NA')
    from raw

    union all

    select 'minute_non_entiere_hors_NA',
           count(*) filter (where trim(minute) <> 'NA' and try_cast(trim(minute) as integer) is null)
    from raw

)

select *
from issues
where nb > 0

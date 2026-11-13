{{ config(severity='warn') }}
-- Avertit si la validation du staging a supprimé des lignes du brut
select *
from (
    select
        (select count(*) from {{ source('raw', 'raw_shootouts') }}) as raw_rows,
        (select count(*) from {{ ref('stg_shootouts') }})           as stg_rows
)
where raw_rows <> stg_rows

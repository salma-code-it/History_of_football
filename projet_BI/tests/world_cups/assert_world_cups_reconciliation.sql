-- Retourne une ligne si une édition est perdue ou dupliquée entre les couches
with c as (
    select
        (select count(*) from {{ ref('stg_world_cups') }})  as stg_rows,
        (select count(*) from {{ ref('int_world_cups') }})  as int_rows,
        (select count(*) from {{ ref('dim_world_cup') }})   as dim_rows,
        (select count(*) from {{ ref('fct_world_cups') }})  as fct_rows
)
select * from c
where stg_rows <> int_rows
   or int_rows <> dim_rows
   or int_rows <> fct_rows

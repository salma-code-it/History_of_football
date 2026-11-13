-- Retourne une ligne si les volumes ne se réconcilient pas entre les couches
with c as (
    select
        (select count(*) from {{ ref('stg_shootouts') }})                                          as stg_rows,
        (select count(*) from {{ ref('int_shootouts') }})                                          as int_rows,
        (select count(*) from {{ ref('int_shootouts') }} where match_link_status = 'Matched')      as int_matched,
        (select count(*) from {{ ref('fct_shootouts') }})                                          as fct_rows,
        (select sum(shootouts_played) from {{ ref('int_team_shootouts') }})                        as team_rows
)
select * from c
where stg_rows <> int_rows
   or int_matched <> fct_rows
   or team_rows <> 2 * int_rows

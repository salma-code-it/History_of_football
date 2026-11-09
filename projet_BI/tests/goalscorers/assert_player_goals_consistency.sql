select 'player_total_mismatch' as test_name,
       cast(p.total as varchar) as detail_a,
       cast(e.n as varchar) as detail_b
from (select sum(total_goals) as total from {{ ref('int_player_goals') }}) p
cross join (
    select count(*) as n from {{ ref('int_goals_enriched') }}
    where scorer is not null and is_individual_scorer
) e
where p.total <> e.n

union all
-- noms identiques à la casse près (deviendraient 2 joueurs)
select 'case_variants', lower(scorer), string_agg(distinct scorer, ' / ')
from {{ ref('int_player_goals') }}
group by lower(scorer)
having count(*) > 1
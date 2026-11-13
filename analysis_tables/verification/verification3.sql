-- 1. Nombre de lignes par couche (shootouts, former_names, world cups)
select 'raw_shootouts' as couche, count(*) as nb from raw_shootouts
union all select 'stg_shootouts', count(*) from stg_shootouts
union all select 'int_shootouts', count(*) from int_shootouts
union all select 'fct_shootouts', count(*) from fct_shootouts
union all select 'int_team_shootouts', count(*) from int_team_shootouts
union all select 'fct_team_shootouts', count(*) from fct_team_shootouts
union all select 'raw_former_names', count(*) from raw_former_names
union all select 'stg_former_names', count(*) from stg_former_names
union all select 'int_team_name_history', count(*) from int_team_name_history
union all select 'raw_world_cups', count(*) from raw_world_cups
union all select 'stg_world_cups', count(*) from stg_world_cups
union all select 'int_world_cups', count(*) from int_world_cups
union all select 'dim_world_cup', count(*) from dim_world_cup
union all select 'fct_world_cups', count(*) from fct_world_cups;

-- 2. Statut qualité des tirs au but
select shootout_data_status, count(*) as nb
from int_shootouts
group by 1
order by 2 desc;

-- 3. Cohérence : chaque séance compte 2 équipes (les deux valeurs doivent être égales)
select
    (select count(*) from int_shootouts) * 2 as attendu,
    (select sum(shootouts_played) from int_team_shootouts) as obtenu;

-- 4. Noms de Coupe du monde absents de dim_team (doit être vide)
select edition_label, champion_team as team from int_world_cups
where champion_team not in (select team_name from dim_team)
union all
select edition_label, runner_up_team from int_world_cups
where runner_up_team not in (select team_name from dim_team);

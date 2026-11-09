-- 1. Nombre de lignes par couche
select 'raw_results' as couche, count(*) as nb from raw_results
union all select 'stg_results', count(*) from stg_results
union all select 'int_match_results', count(*) from int_match_results
union all select 'fct_matches', count(*) from fct_matches
union all select 'int_team_match_performance', count(*) from int_team_match_performance
union all select 'fct_team_match_performance', count(*) from fct_team_match_performance
union all select 'dim_team', count(*) from dim_team
union all select 'fct_team_statistics', count(*) from fct_team_statistics
union all select 'dim_tournament', count(*) from dim_tournament
union all select 'dim_location', count(*) from dim_location
union all select 'dim_date', count(*) from dim_date;

-- 2. Répartition des résultats
select
    match_result,count(*) as nb,
    round(100.0 * count(*) / sum(count(*)) over (), 2) as pct
from fct_matches
group by 1
order by 2 desc;

-- 3. Buts et 0-0
select
    count(*) as matchs,
    sum(total_goals)  as buts,
    round(avg(total_goals), 2)  as buts_par_match,
    count(*) filter (where home_score = 0 and away_score = 0) as matchs_0_0
from fct_matches;

-- 4. Cohérence entre les deux tables de faits (les 3 valeurs doivent être égales)
select
    (select sum(total_goals)   from fct_matches)                as buts_fct_matches,
    (select sum(goals_for)     from fct_team_match_performance) as buts_marques,
    (select sum(goals_against) from fct_team_match_performance) as buts_encaisses;

-- 5. Victoires = défaites, nuls comptés 2 fois
select
    sum(win_flag)  as victoires,
    sum(loss_flag) as defaites,
    sum(draw_flag) as nuls_comptes_2_fois
from fct_team_match_performance;

-- 6. Le total des matchs par équipe = nombre de lignes de fct_team_match_performance
select sum(total_matches) as total_matchs_equipes from fct_team_statistics;

-- 7. Catégories de tournois
select tournament_category, count(*) as tournois
from dim_tournament
group by 1
order by 2 desc;
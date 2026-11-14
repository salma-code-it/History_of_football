-- 1. FIFA : les noms d'équipes absents de results (test assert_fifa_team_names_in_results = 8 noms)
select source_team_name, count(*) as nb_dates, min(ranking_date) as premiere_date, max(ranking_date) as derniere_date
from int_fifa_ranking
where results_link_status = 'Unmatched'
group by 1
order by nb_dates desc;

-- 1bis. Le total doit être égal aux 2138 lignes du test relationships_fct_fifa_ranking_team_key
select count(*) as lignes_fifa_non_reliees
from int_fifa_ranking
where results_link_status = 'Unmatched';

-- 2. Tirs au but incohérents avec results (test assert_shootouts_link_qualify = 2 statuts)
with r as (select match_date, home_team, away_team, home_score, away_score from int_match_results)
select
    s.shootout_id, s.match_date, s.home_team, s.away_team, s.winner, s.shootout_data_status,
    s.home_score, s.away_score,
    case
        when s.shootout_data_status = 'Not a draw in results' then 'Score de results différent d''un match nul'
        when exists (select 1 from r where r.match_date = s.match_date and r.home_team = s.home_team and r.away_team = s.away_team)
            then 'Match ambigu dans results (plusieurs matchs)'
        when exists (select 1 from r where r.match_date = s.match_date and r.home_team = s.away_team and r.away_team = s.home_team)
            then 'Domicile et extérieur inversés dans results'
        when exists (select 1 from r where r.home_team = s.home_team and r.away_team = s.away_team
                       and r.match_date between s.match_date - interval 1 day and s.match_date + interval 1 day)
            then 'Date décalée de 1 jour dans results'
        else 'Match introuvable dans results'
    end as cause_probable
from int_shootouts as s
where s.shootout_data_status <> 'Consistent'
order by s.shootout_data_status, s.match_date;

-- 3. results : les matchs qui partagent la même date et les mêmes équipes (test assert_stg_results_duplicate_match_triplet = 2 lignes)
select match_date, home_team, away_team, home_score, away_score, tournament, city, daily_match_seq
from stg_results
where (match_date, home_team, away_team) in (
    select match_date, home_team, away_team from stg_results group by 1, 2, 3 having count(*) > 1
)
order by match_date, home_team, away_team, daily_match_seq;

-- 3bis. Ces matchs ont-ils des buts ou des tirs au but qui ne peuvent pas être reliés ?
select
    (select count(*) from int_unmatched_goals where unmatched_reason = 'Ambiguous match in results') as buts_non_relies_car_ambigus,
    (select count(*) from int_shootouts where match_link_status = 'Unmatched')                       as tirs_au_but_non_relies;

-- 4. goalscorers : les 10 doublons complets supprimés au staging (le test brut en affiche 20 lignes = 10 paires)
select date, home_team, away_team, team, scorer, minute, own_goal, penalty, count(*) as occurrences
from raw_goalscorers
where nullif(trim(scorer), '') is not null and upper(trim(scorer)) <> 'NA'
  and nullif(trim(minute), '') is not null and upper(trim(minute)) <> 'NA'
group by all
having count(*) > 1
order by date;
with raw as (
    select * from raw_goalscorers
),

stg as (
    select * from stg_goalscorers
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

stg_dup as (
    select
        scorer,
        minute,
        count(*) over (
            partition by match_date, home_team, away_team, team, scorer, minute, own_goal, penalty
        ) as nb
    from stg
),

checks as (

    -- Comptages
    select 1 as ordre, 'Lignes dans raw_goalscorers' as controle, count(*) as valeur, 47914 as attendu from raw
    union all select 2, 'Lignes dans stg_goalscorers', count(*), 47904 from stg
    union all select 3, 'goal_id uniques (doit etre = lignes du staging)', count(distinct goal_id), 47904 from stg

    -- Doublons
    union all select 4, 'Doublons complets supprimes (buteur et minute connus)',
                        count(*) filter (where rn > 1 and is_complete), 10 from flagged
    union all select 5, 'Lignes identiques avec NA conservees (vrais buts distincts)',
                        count(*) filter (where rn > 1 and not is_complete), 69 from flagged
    union all select 6, 'Lignes retirees au total (raw - staging)',
                        (select count(*) from raw) - (select count(*) from stg), 10

    -- Valeurs inconnues converties en NULL
    union all select 7, 'Minutes NA converties en NULL', count(*) filter (where minute is null), 254 from stg
    union all select 8, 'Buteurs NA convertis en NULL', count(*) filter (where scorer is null), 44 from stg

    -- Profil des données
    union all select 9,  'Own goals', count(*) filter (where own_goal), 936 from stg
    union all select 10, 'Penalties', count(*) filter (where penalty), 3266 from stg
    union all select 11, 'Minute minimale', min(minute), 1 from stg
    union all select 12, 'Minute maximale', max(minute), 122 from stg
    union all select 13, 'Equipes distinctes', count(distinct team), 220 from stg
    union all select 14, 'Matchs distincts avec buts', count(distinct match_id), 15540 from stg

    -- Anomalies : toutes doivent valoir 0
    union all select 15, 'ANOMALIE valeurs manquantes (colonnes obligatoires)',
                        count(*) filter (where match_date is null or home_team is null or away_team is null
                                            or team is null or own_goal is null or penalty is null), 0 from stg
    union all select 16, 'ANOMALIE doublons complets restants',
                        (select count(*) from stg_dup where nb > 1 and scorer is not null and minute is not null), 0
    union all select 17, 'ANOMALIE team absente du match',
                        count(*) filter (where team <> home_team and team <> away_team), 0 from stg
    union all select 18, 'ANOMALIE equipe contre elle-meme',
                        count(*) filter (where lower(home_team) = lower(away_team)), 0 from stg
    union all select 19, 'ANOMALIE date future',
                        count(*) filter (where match_date > current_date), 0 from stg
    union all select 20, 'ANOMALIE minute inferieure a 1',
                        count(*) filter (where minute < 1), 0 from stg
    union all select 21, 'ANOMALIE marqueur NA ou chaine vide restant',
                        count(*) filter (where trim(scorer) in ('', 'NA') or trim(team) in ('', 'NA')), 0 from stg

)

select
    ordre,
    controle,
    valeur,
    attendu,
    case when valeur = attendu then 'OK' else 'ECART' end as statut
from checks
order by ordre;


-- REQUÊTE 2 : les 10 doublons complets supprimés (lignes exactes)
select
    date, home_team, away_team, team, scorer, minute, own_goal, penalty,
    count(*) as occurrences,
    count(*) - 1 as lignes_supprimees
from raw_goalscorers
where nullif(nullif(trim(scorer), ''), 'NA') is not null
  and try_cast(trim(minute) as integer) is not null
group by date, home_team, away_team, team, scorer, minute, own_goal, penalty
having count(*) > 1
order by date;


-- REQUÊTE 3 : les 10 groupes de lignes identiques avec NA les plus gros (conservées)
select
    date, home_team, away_team, team, scorer, minute,
    count(*) as lignes_conservees
from raw_goalscorers
where nullif(nullif(trim(scorer), ''), 'NA') is null
   or try_cast(trim(minute) as integer) is null
group by date, home_team, away_team, team, scorer, minute, own_goal, penalty
having count(*) > 1
order by lignes_conservees desc, date
limit 10;
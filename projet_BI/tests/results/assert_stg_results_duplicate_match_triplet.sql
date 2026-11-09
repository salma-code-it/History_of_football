{{ config(severity='warn') }}
-- Même date + mêmes équipes : le match est ambigu pour la jointure avec goalscorers.
-- Cas connu : Tahiti - New Caledonia, 1974-02-17 (scores 1-2 et 2-1, source ambiguë).
select match_key, match_date, home_team, away_team, home_score, away_score,
       tournament, city, country
from (
    select *, count(*) over (partition by match_date, home_team, away_team) as nb
    from {{ ref('stg_results') }}
)
where nb > 1
{{ config(severity='warn') }}
-- Tournois tombés dans la catégorie par défaut : à classer dans int_match_results.
select tournament_name, count(*) as matches
from {{ ref('int_match_results') }}
where tournament_category = 'Other international competitions'
group by tournament_name
order by matches desc
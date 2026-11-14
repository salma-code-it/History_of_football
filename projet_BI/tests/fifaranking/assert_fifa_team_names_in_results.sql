{{ config(severity='warn') }}
-- Équipes FIFA sans correspondance dans results : à ajouter dans int_team_name_map
select source_team_name, team as team_after_mapping, count(*) as ranking_rows
from {{ ref('int_fifa_ranking') }}
where results_link_status = 'Unmatched'
group by 1, 2
order by ranking_rows desc
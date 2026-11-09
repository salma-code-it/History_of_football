-- fct_team_statistics : 1 ligne = 1 équipe, totaux historiques.
select
    {{ dbt_utils.generate_surrogate_key(['team']) }} as team_key,
    *
from {{ ref('int_team_statistics') }}
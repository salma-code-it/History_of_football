-- fct_team_shootouts : grain = une équipe, bilan historique des tirs au but
select
    {{ dbt_utils.generate_surrogate_key(['team']) }} as team_key,
    *
from {{ ref('int_team_shootouts') }}

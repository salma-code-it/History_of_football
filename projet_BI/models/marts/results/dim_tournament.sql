select distinct
    {{ dbt_utils.generate_surrogate_key(['tournament_name']) }} as tournament_key,
    tournament_name,
    tournament_category,
    tournament_stage,
    is_friendly
from {{ ref('int_match_results') }}
where tournament_name is not null

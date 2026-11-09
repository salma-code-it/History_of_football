select distinct
    {{ dbt_utils.generate_surrogate_key(['city', 'host_country']) }} as location_key,
    city,
    host_country
from {{ ref('int_match_results') }}

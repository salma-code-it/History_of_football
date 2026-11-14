{{ config(severity='warn') }}
-- Séances de tirs au but non cohérentes avec results
select shootout_data_status, count(*) as nb
from {{ ref('int_shootouts') }}
where shootout_data_status <> 'Consistent'
group by 1
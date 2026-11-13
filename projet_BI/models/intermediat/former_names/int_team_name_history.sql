-- int_team_name_history : 1 ligne = 1 équipe (nom actuel) avec l'historique de ses anciens noms
select
    current_name                                              as team,
    count(*)                                                  as nb_former_names,
    string_agg(former_name, ' | ' order by start_date)        as former_names,
    min(start_date)                                           as first_former_name_start,
    max(end_date)                                             as last_former_name_end

from {{ ref('stg_former_names') }}
group by current_name

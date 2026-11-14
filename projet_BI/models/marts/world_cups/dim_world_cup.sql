-- dim_world_cup : 1 ligne = 1 édition de la Coupe du monde
select
    {{ dbt_utils.generate_surrogate_key(['world_cup_year']) }} as world_cup_key,
    world_cup_year,
    world_cup_decade,
    edition_number,
    host_country,
    edition_label,
    champion_team,
    runner_up_team,
    third_place_team,
    fourth_place_team
from {{ ref('int_world_cups') }}
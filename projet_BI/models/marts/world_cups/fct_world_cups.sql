-- fct_world_cups : grain = une édition de la Coupe du monde (mesures + podium)
select
    {{ dbt_utils.generate_surrogate_key(['world_cup_year']) }} as world_cup_key,

    case when champion_team is not null
         then {{ dbt_utils.generate_surrogate_key(['champion_team']) }} end       as champion_team_key,
    case when runner_up_team is not null
         then {{ dbt_utils.generate_surrogate_key(['runner_up_team']) }} end      as runner_up_team_key,
    case when third_place_team is not null
         then {{ dbt_utils.generate_surrogate_key(['third_place_team']) }} end    as third_place_team_key,
    case when fourth_place_team is not null
         then {{ dbt_utils.generate_surrogate_key(['fourth_place_team']) }} end   as fourth_place_team_key,

    goals_scored,
    qualified_teams,
    matches_played,
    attendance,
    goals_per_match,
    attendance_per_match

from {{ ref('int_world_cups') }}

-- fct_world_cups : grain = une édition de la Coupe du monde (mesures + podium)
select
    {{ dbt_utils.generate_surrogate_key(['wc.world_cup_year']) }} as world_cup_key,

    champ.team_key  as champion_team_key,
    runner.team_key as runner_up_team_key,
    third.team_key  as third_place_team_key,
    fourth.team_key as fourth_place_team_key,
    host.team_key   as host_team_key,

    wc.goals_scored,
    wc.qualified_teams,
    wc.matches_played,
    wc.attendance,
    wc.goals_per_match,
    wc.attendance_per_match,

    (wc.champion_team = wc.host_country) as host_won

from {{ ref('int_world_cups') }} wc
left join {{ ref('dim_team') }} champ  on wc.champion_team     = champ.team_name
left join {{ ref('dim_team') }} runner on wc.runner_up_team    = runner.team_name
left join {{ ref('dim_team') }} third  on wc.third_place_team  = third.team_name
left join {{ ref('dim_team') }} fourth on wc.fourth_place_team = fourth.team_name
left join {{ ref('dim_team') }} host   on wc.host_country      = host.team_name
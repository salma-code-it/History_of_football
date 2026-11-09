-- fct_team_match_performance : 1 ligne = 1 équipe dans 1 match (2 lignes par match).
select
    match_key,
    cast(strftime(match_date, '%Y%m%d') as integer)                          as date_key,
    {{ dbt_utils.generate_surrogate_key(['team']) }}                         as team_key,
    {{ dbt_utils.generate_surrogate_key(['opponent']) }}                     as opponent_team_key,
    {{ dbt_utils.generate_surrogate_key(['tournament_name']) }}              as tournament_key,
    {{ dbt_utils.generate_surrogate_key(['city', 'host_country']) }}         as location_key,
    venue_role,
    is_neutral,
    result,
    goals_for,
    goals_against,
    goal_difference,
    win_flag,
    draw_flag,
    loss_flag,
    clean_sheet_flag
from {{ ref('int_team_match_performance') }}

-- fct_goals.sql =>grain : un but, uniquement les matchs liés à results)
select
    g.goal_id,
    g.match_key,
    m.date_key,
    m.tournament_key,
    m.location_key,
    {{ dbt_utils.generate_surrogate_key(['g.credited_team']) }} as scoring_team_key,
    {{ dbt_utils.generate_surrogate_key(['g.opponent']) }}      as opponent_team_key,
    case when g.is_individual_scorer then md5(trim(g.scorer)) end as player_key,
    {{ dbt_utils.generate_surrogate_key(['g.goal_type']) }}     as goal_type_key,
    g.scoring_side,
    g.minute,
    g.goal_period,
    g.match_half,
    g.is_second_half,
    g.is_after_75,
    g.own_goal,
    g.penalty,
    1 as goal_count
from {{ ref('int_goals_enriched') }} g
inner join {{ ref('fct_matches') }} m
    on g.match_key = m.match_key
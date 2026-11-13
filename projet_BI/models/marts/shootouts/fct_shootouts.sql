-- fct_shootouts : grain = une séance de tirs au but (uniquement les matchs liés à results)
select
    s.shootout_id,
    s.match_key,
    m.date_key,
    m.tournament_key,
    m.location_key,
    m.home_team_key,
    m.away_team_key,
    {{ dbt_utils.generate_surrogate_key(['s.winner']) }} as winner_team_key,
    {{ dbt_utils.generate_surrogate_key(['s.loser']) }}  as loser_team_key,
    s.winner_side,
    s.first_shooter_side,
    s.first_shooter_won,
    s.is_regulation_draw,
    s.shootout_data_status,
    1 as shootout_count
from {{ ref('int_shootouts') }} s
inner join {{ ref('fct_matches') }} m
    on s.match_key = m.match_key

select
    player_key,
    scorer as player_name,
    first_scoring_year,
    last_scoring_year,
    different_teams
from {{ ref('int_player_goals') }}
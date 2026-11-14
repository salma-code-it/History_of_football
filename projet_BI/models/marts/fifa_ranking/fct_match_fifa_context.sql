-- grain:un match
select
    f.match_key,
    m.date_key,
    m.home_team_key,
    m.away_team_key,
    m.tournament_key,
    m.location_key,
    f.home_fifa_rank, f.away_fifa_rank,
    f.home_fifa_points, f.away_fifa_points,
    f.rank_advantage_home, f.points_difference_home,
    f.home_ranking_age_days, f.away_ranking_age_days,
    f.both_teams_ranked, f.has_recent_ranking,
    f.favorite_side, f.result_vs_ranking
from {{ ref('int_match_fifa_context') }} f
inner join {{ ref('fct_matches') }} m on f.match_key = m.match_key
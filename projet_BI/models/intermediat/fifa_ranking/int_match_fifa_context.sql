-- grain : un match, classement connu juste avant le match
with matches as (
    select match_key, match_date, home_team, away_team, match_result
    from {{ ref('int_match_results') }}
),

fifa as (
    select team, ranking_date, fifa_rank, total_points, ranking_method
    from {{ ref('int_fifa_ranking') }}
    where results_link_status = 'Matched'
),

home as (
    select m.match_key, f.ranking_date as home_ranking_date, f.fifa_rank as home_fifa_rank,
           f.total_points as home_fifa_points, f.ranking_method
    from matches m
    asof left join fifa f on m.home_team = f.team and m.match_date > f.ranking_date
),

away as (
    select m.match_key, f.ranking_date as away_ranking_date, f.fifa_rank as away_fifa_rank,
           f.total_points as away_fifa_points
    from matches m
    asof left join fifa f on m.away_team = f.team and m.match_date > f.ranking_date
),

joined as (
    select
        m.match_key, m.match_date, m.home_team, m.away_team, m.match_result,
        h.home_ranking_date, a.away_ranking_date,
        h.home_fifa_rank, a.away_fifa_rank,
        h.home_fifa_points, a.away_fifa_points,
        h.ranking_method,
        date_diff('day', h.home_ranking_date, m.match_date) as home_ranking_age_days,
        date_diff('day', a.away_ranking_date, m.match_date) as away_ranking_age_days
    from matches m
    join home h using (match_key)
    join away a using (match_key)
)

select
    *,
    (home_fifa_rank is not null and away_fifa_rank is not null) as both_teams_ranked,
    -- Classement connu et récent (une édition tous les ~mois)
    (coalesce(home_ranking_age_days, 9999) <= 200
     and coalesce(away_ranking_age_days, 9999) <= 200)          as has_recent_ranking,
    away_fifa_rank - home_fifa_rank                              as rank_advantage_home,
    round(home_fifa_points - away_fifa_points, 2)                as points_difference_home,
    case
        when home_fifa_points is null or away_fifa_points is null then 'Unknown'
        when home_fifa_points > away_fifa_points then 'Home'
        when home_fifa_points < away_fifa_points then 'Away'
        else 'Equal'
    end as favorite_side,
    case
        when home_fifa_points is null or away_fifa_points is null
          or home_fifa_points = away_fifa_points then 'Unknown'
        when match_result = 'Draw' then 'Draw'
        when (home_fifa_points > away_fifa_points and match_result = 'Home Win')
          or (home_fifa_points < away_fifa_points and match_result = 'Away Win') then 'Favorite won'
        else 'Upset'
    end as result_vs_ranking
from joined

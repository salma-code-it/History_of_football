-- grain : une équipe
select
    team,
    count(*)                                  as rankings_count,
    min(ranking_date)                         as first_ranking_date,
    max(ranking_date)                         as last_ranking_date,
    min(fifa_rank)                            as best_rank,
    max(fifa_rank)                            as worst_rank,
    count(*) filter (where is_number_one)     as editions_at_number_one,
    arg_max(fifa_rank, ranking_date)          as latest_rank,
    arg_max(total_points, ranking_date)       as latest_points,
    arg_max(team_code, ranking_date)          as latest_team_code,
    arg_max(confederation, ranking_date)      as latest_confederation
from {{ ref('int_fifa_ranking') }}
where results_link_status = 'Matched'
group by team
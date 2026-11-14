-- grain : une équipe à une date
select
    fifa_ranking_id,
    cast(strftime(ranking_date, '%Y%m%d') as integer)                    as date_key,
    {{ dbt_utils.generate_surrogate_key(['team']) }}                     as team_key,
    confederation,
    ranking_method,
    fifa_rank,
    total_points,
    rank_change_calc,
    points_change,
    is_number_one,
    is_first_ranking,
    rank_was_missing,
    results_link_status
from {{ ref('int_fifa_ranking') }}
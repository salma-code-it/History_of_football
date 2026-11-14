-- grain : une équipe à une date
{% set method_change_date = var('fifa_method_change_date', '2018-08-16') %}

with fifa as (select * from {{ ref('stg_fifa_ranking') }}),

results_teams as (
    select home_team as team from {{ ref('int_match_results') }}
    union
    select away_team from {{ ref('int_match_results') }}
),

standardized as (
    select
        f.*,
        case
            when f.team in (select team from results_teams) then f.team
            else coalesce(m.standard_name, f.team)
        end as team_standard
    from fifa f
    left join {{ ref('int_team_name_map') }} m on f.team = m.source_name
),

-- Deux noms FIFA ramenés au même nom (ex. Serbia and Montenegro / Serbia) :
-- on garde celui qui porte déjà le nom de results, puis celui qui a le plus de points
deduplicated as (
    select * from standardized
    qualify row_number() over (
        partition by team_standard, ranking_date
        order by (team = team_standard) desc, total_points desc
    ) = 1
),

ranked as (
    select
        *,
        coalesce(
            source_rank,
            rank() over (partition by ranking_date order by total_points desc)
        ) as fifa_rank,
        case when ranking_date >= date '{{ method_change_date }}'
             then 'Post-2018 method' else 'Pre-2018 method' end as ranking_method
    from deduplicated
),

lagged as (
    select
        *,
        lag(ranking_date)   over w as previous_ranking_date,
        lag(total_points)   over w as previous_ranking_points,
        lag(fifa_rank)      over w as previous_fifa_rank,
        lag(ranking_method) over w as previous_ranking_method
    from ranked
    window w as (partition by team_standard order by ranking_date)
)

select
    fifa_ranking_id,
    ranking_date,
    cast(extract(year from ranking_date) as integer)                as ranking_year,
    team_standard                                                   as team,
    team                                                            as source_team_name,
    team_code,
    confederation,
    total_points,
    source_rank,
    fifa_rank,
    (source_rank is null)                                           as rank_was_missing,
    (fifa_rank = 1)                                                 as is_number_one,
    ranking_method,
    (previous_ranking_date is null)                                 as is_first_ranking,
    previous_ranking_date,
    -- Variation des points : pas comparable si l'échelle a changé entre deux éditions
    case when previous_ranking_date is null
          or previous_ranking_method <> ranking_method then null
         else total_points - previous_ranking_points end            as points_change,
    case when previous_ranking_date is null then null
         else previous_fifa_rank - fifa_rank end                    as rank_change_calc,
    case when team_standard in (select team from results_teams)
         then 'Matched' else 'Unmatched' end                        as results_link_status
from lagged
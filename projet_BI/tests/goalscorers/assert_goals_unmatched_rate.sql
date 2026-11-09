{{ config(severity='warn') }}
-- Seuil réglable : --vars '{max_unmatched_goal_pct: 2}'
select *
from (
    select
        count(*) as total_goals,
        count(*) filter (where match_link_status = 'Unmatched') as unmatched_goals,
        round(100.0 * count(*) filter (where match_link_status = 'Unmatched') / count(*), 2) as unmatched_pct
    from {{ ref('int_goals_enriched') }}
)
where unmatched_pct > {{ var('max_unmatched_goal_pct', 1) }}
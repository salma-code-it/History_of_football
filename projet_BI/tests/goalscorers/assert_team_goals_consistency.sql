with m as (
    select match_key, goals_total from {{ ref('int_match_goals') }}
),
t as (
    select match_key, sum(recorded_goals) as recorded, count(*) as nb_rows
    from {{ ref('int_team_goals') }}
    group by match_key
)
select m.match_key, m.goals_total, t.recorded, t.nb_rows
from m left join t using (match_key)
where t.nb_rows is null or t.nb_rows <> 2 or t.recorded <> m.goals_total
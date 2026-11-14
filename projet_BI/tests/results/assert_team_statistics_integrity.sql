with s as (select * from {{ ref('int_team_statistics') }})

select 'team_totals_inconsistent' as test_name, team,
       'matches=' || total_matches || ' w/d/l=' || total_wins || '/' || total_draws || '/' || total_losses
       || ' points=' || total_points
       || ' home/away/neutral=' || home_matches || '/' || away_matches || '/' || neutral_matches as detail
from s
where total_wins + total_draws + total_losses <> total_matches
   or total_points <> 3 * total_wins + total_draws
   -- home, away et neutral partitionnent les matchs (venue_type) : un match neutre n'est ni home ni away
   or home_matches + away_matches + neutral_matches <> total_matches
union all
select 'global_totals_inconsistent', cast(null as varchar),
       'matches=' || tm || ' expected=' || 2 * n || ' wins=' || w || ' losses=' || l
       || ' scored=' || gs || ' conceded=' || gc
from (
    select sum(total_matches) as tm, sum(total_wins) as w, sum(total_losses) as l,
           sum(total_draws) as d, sum(total_goals_scored) as gs, sum(total_goals_conceded) as gc,
           (select count(*) from {{ ref('int_match_results') }}) as n
    from s
)
where tm <> 2 * n or w <> l or gs <> gc or d % 2 <> 0
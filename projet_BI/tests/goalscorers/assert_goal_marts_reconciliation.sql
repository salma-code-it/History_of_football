with c as (
    select
        (select count(*) from {{ ref('int_goals_enriched') }} where match_key is not null) as enriched_matched,
        (select count(*) from {{ ref('fct_goals') }}) as fct_goals,
        (select sum(goals_total) from {{ ref('fct_match_goals') }}) as match_goals,
        (select sum(recorded_goals) from {{ ref('fct_team_match_goals') }}) as team_goals,
        (select sum(total_goals) from {{ ref('fct_player_statistics') }}) as player_goals,
        (select count(*) from {{ ref('fct_goals') }} where player_key is not null) as fct_player_goals,
        (select count(*) from {{ ref('int_unmatched_goals') }}
          where scorer is not null and not own_goal) as unmatched_player_goals
)
select * from c
where fct_goals <> enriched_matched
   or match_goals <> fct_goals
   or team_goals <> fct_goals
   or player_goals <> fct_player_goals + unmatched_player_goals
-- int_team_shootouts : 1 ligne = 1 équipe, bilan de ses séances de tirs au but
with sides as (

    select winner as team, 1 as won, match_date from {{ ref('int_shootouts') }}

    union all

    select loser as team, 0 as won, match_date from {{ ref('int_shootouts') }}

)

select
    team,
    count(*)                                         as shootouts_played,
    sum(won)                                         as shootouts_won,
    count(*) - sum(won)                              as shootouts_lost,
    round(100.0 * sum(won) / count(*), 2)            as shootout_win_percentage,
    min(match_date)                                  as first_shootout_date,
    max(match_date)                                  as last_shootout_date

from sides
group by team

with source as (select * from {{ source('raw', 'raw_goalscorers') }}),

cleaned as (

    select
        try_cast(date as date)                      as match_date,
        nullif(trim(home_team), '')                 as home_team,
        nullif(trim(away_team), '')                 as away_team,
        nullif(trim(team), '')                      as team,
        nullif(nullif(trim(scorer), ''), 'NA')      as scorer,
        try_cast(trim(minute) as integer)           as minute,
        try_cast(own_goal as boolean)               as own_goal,
        try_cast(penalty as boolean)                as penalty
    from source

),

numbered as (

    select
        *,
        row_number() over (
            partition by match_date, home_team, away_team, team, scorer, minute, own_goal, penalty
        ) as dup_seq
    from cleaned

),

deduplicated as (

    select * from numbered
    {% if var('remove_exact_duplicates', true) %}
    where dup_seq = 1
       or scorer is null
       or minute is null
    {% endif %}

),

validated as (

    select * from deduplicated
    where match_date is not null
      and match_date <= current_date
      and home_team is not null
      and away_team is not null
      and team is not null
      and (team = home_team or team = away_team)
      and lower(home_team) <> lower(away_team)
      and own_goal is not null
      and penalty is not null
      and (minute is null or minute >= 1)

)

select
    md5(concat_ws('|',
        cast(match_date as varchar), home_team, away_team, team,
        coalesce(scorer, '<NA>'), coalesce(cast(minute as varchar), '<NA>'),
        cast(own_goal as varchar), cast(penalty as varchar), cast(dup_seq as varchar)
    ))                                                      as goal_id,
    md5(concat_ws('|', cast(match_date as varchar), home_team, away_team)) as match_id,
    match_date,
    home_team,
    away_team,
    team,
    scorer,
    minute,
    own_goal,
    penalty
from validated
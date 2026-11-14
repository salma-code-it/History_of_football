with matches as (

    select * from {{ ref('int_match_results') }}

),

sides as (

    select
        match_key,
        match_date,
        match_year,
        match_decade,

        home_team as team,
        away_team as opponent,

        'Home' as venue_role,

        home_score as goals_for,
        away_score as goals_against,

        match_result,

        tournament_name,
        tournament_category,
        tournament_stage,
        is_friendly,

        city,
        host_country,
        is_neutral

    from matches

    union all

    select
        match_key,
        match_date,
        match_year,
        match_decade,

        away_team as team,
        home_team as opponent,

        'Away' as venue_role,

        away_score as goals_for,
        home_score as goals_against,

        match_result,

        tournament_name,
        tournament_category,
        tournament_stage,
        is_friendly,

        city,
        host_country,
        is_neutral

    from matches

)

select

    *,
    case when is_neutral then 'Neutral' else venue_role end        as venue_type,
    md5(concat_ws('|', match_key, venue_role))                     as team_match_key,
    goals_for - goals_against as goal_difference,

    case
        when goals_for > goals_against then 'Win'
        when goals_for < goals_against then 'Loss'
        else 'Draw'
    end as result,

    case
        when goals_for > goals_against then 1
        else 0
    end as win_flag,

    case
        when goals_for = goals_against then 1
        else 0
    end as draw_flag,

    case
        when goals_for < goals_against then 1
        else 0
    end as loss_flag,

    case
        when goals_against = 0 then 1
        else 0
    end as clean_sheet_flag

from sides
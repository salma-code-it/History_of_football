with team_matches as (select * from {{ ref('int_team_match_performance') }}),

team_statistics as (
    select
        team,

        -- General match statistics
        count(*) as total_matches,
        sum(win_flag) as total_wins,
        sum(draw_flag) as total_draws,
        sum(loss_flag) as total_losses,

        -- Goals statistics
        sum(goals_for) as total_goals_scored,
        sum(goals_against) as total_goals_conceded,

        sum(goals_for) - sum(goals_against) as total_goal_difference,

        -- Points: 3 for a win, 1 for a draw
        sum(
            case
                when result = 'Win' then 3
                when result = 'Draw' then 1
                else 0
            end
        ) as total_points,

        -- Clean sheets
        sum(clean_sheet_flag) as total_clean_sheets,

        -- Home and away statistics
        sum(case when venue_role = 'Home' then 1 else 0 end) as home_matches,
        sum(case when venue_role = 'Away' then 1 else 0 end) as away_matches,
        -- Neutral matches
        sum(case when is_neutral = true then 1 else 0 end) as neutral_matches,
        -- First and last match
        min(match_date) as first_match_date,
        max(match_date) as last_match_date

    from team_matches
    group by team

)

select
    team,total_matches,total_wins,total_draws,total_losses,
    total_goals_scored,total_goals_conceded,total_goal_difference,
    total_points,total_clean_sheets,home_matches,away_matches,neutral_matches,
    first_match_date,last_match_date,

    -- Win percentage
    round(100.0 * total_wins / nullif(total_matches, 0),2) as win_percentage,
    -- Draw percentage
    round(100.0 * total_draws / nullif(total_matches, 0),2) as draw_percentage,

    -- Loss percentage
    round(100.0 * total_losses / nullif(total_matches, 0),2) as loss_percentage,

    -- Average goals scored per match
    round(total_goals_scored * 1.0 / nullif(total_matches, 0),2) as average_goals_scored,

    -- Average goals conceded per match
    round(total_goals_conceded * 1.0 / nullif(total_matches, 0),2) as average_goals_conceded

from team_statistics

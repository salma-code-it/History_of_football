-- 1 ligne = 1 but
{% set flip_own_goals = not var('own_goal_team_is_beneficiary', true) %}

WITH goals AS (

    SELECT * FROM {{ ref('stg_goalscorers') }}

),

matches AS (

    SELECT match_key, match_date, home_team, away_team
    FROM {{ ref('int_match_results') }}

    -- Avoid ambiguous match relationships
    QUALIFY COUNT(*) OVER (PARTITION BY match_date, home_team, away_team) = 1

),

base AS (

    SELECT
        g.goal_id,
        g.match_id,
        m.match_key,
        g.match_date,
        CAST(EXTRACT(YEAR FROM g.match_date) AS INTEGER) AS match_year,
        CAST(FLOOR(EXTRACT(YEAR FROM g.match_date) / 10) * 10 AS INTEGER) AS match_decade,
        g.home_team,
        g.away_team,
        g.team AS source_team,

        {% if flip_own_goals %}
        CASE
            WHEN g.own_goal = TRUE AND g.team = g.home_team THEN g.away_team
            WHEN g.own_goal = TRUE AND g.team = g.away_team THEN g.home_team
            WHEN g.own_goal = TRUE THEN NULL
            ELSE g.team
        END AS credited_team,
        {% else %}
        g.team AS credited_team,
        {% endif %}

        g.scorer,
        g.minute,
        g.own_goal,
        g.penalty,

        CASE WHEN m.match_key IS NOT NULL THEN 'Matched' ELSE 'Unmatched' END
            AS match_link_status

    FROM goals g
    LEFT JOIN matches m
        ON g.match_date = m.match_date
       AND g.home_team = m.home_team
       AND g.away_team = m.away_team

),

enriched AS (

    SELECT
        goal_id,match_id,match_key,match_date,match_year,match_decade,
        home_team,away_team,source_team,credited_team,

        CASE
            WHEN credited_team = home_team THEN away_team
            WHEN credited_team = away_team THEN home_team
        END AS opponent,

        CASE
            WHEN credited_team = home_team THEN 'Home'
            WHEN credited_team = away_team THEN 'Away'
            ELSE 'Unknown'
        END AS scoring_side,

        CASE
            WHEN credited_team = home_team THEN TRUE
            WHEN credited_team = away_team THEN FALSE
            ELSE NULL
        END AS is_home_team_goal,

        CASE
            WHEN credited_team = away_team THEN TRUE
            WHEN credited_team = home_team THEN FALSE
            ELSE NULL
        END AS is_away_team_goal,

        scorer,

        CASE
            WHEN scorer IS NULL THEN FALSE
            WHEN own_goal = TRUE THEN FALSE
            ELSE TRUE
        END AS is_individual_scorer,
        CASE
            WHEN scorer IS NOT NULL AND own_goal = FALSE
            THEN MD5(LOWER(TRIM(scorer)))
        END AS player_key,
        minute,

        CASE
            WHEN minute IS NULL THEN 'Unknown'
            WHEN minute BETWEEN 1 AND 15 THEN '01-15'
            WHEN minute BETWEEN 16 AND 30 THEN '16-30'
            WHEN minute BETWEEN 31 AND 45 THEN '31-45'
            WHEN minute BETWEEN 46 AND 60 THEN '46-60'
            WHEN minute BETWEEN 61 AND 75 THEN '61-75'
            WHEN minute BETWEEN 76 AND 90 THEN '76-90'
            WHEN minute > 90 THEN '90+'
            ELSE 'Invalid'
        END AS goal_period,

        CASE WHEN minute IS NULL THEN NULL WHEN minute <= 45 THEN FALSE ELSE TRUE END
            AS is_second_half,

        CASE WHEN minute IS NULL THEN NULL WHEN minute > 75 THEN TRUE ELSE FALSE END
            AS is_after_75,

        CASE
            WHEN minute IS NULL THEN 'Unknown'
            WHEN minute <= 45 THEN 'First half'
            WHEN minute > 45 THEN 'Second half'
            ELSE 'Extra time'
        END AS match_half,

        own_goal,
        penalty,

        CASE
            WHEN own_goal = TRUE THEN 'Own goal'
            WHEN penalty = TRUE THEN 'Penalty'
            WHEN own_goal = FALSE AND penalty = FALSE THEN 'Regular goal'
            ELSE 'Unknown'
        END AS goal_type,

        match_link_status

    FROM base

)

SELECT * FROM enriched
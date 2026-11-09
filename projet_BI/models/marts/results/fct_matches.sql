SELECT
    -- Clé du fait
    m.match_key,

    -- Clés étrangères vers les dimensions
    d.date_key,
    home.team_key AS home_team_key,
    away.team_key AS away_team_key,
    t.tournament_key,
    l.location_key,

    -- Mesures
    m.home_score,
    m.away_score,
    m.total_goals,
    m.goal_difference,

    -- Indicateurs
    m.match_result,
    m.home_win_flag,
    m.away_win_flag,
    m.draw_flag,
    m.is_neutral

FROM {{ ref('int_match_results') }} AS m

LEFT JOIN {{ ref('dim_date') }} AS d
    ON m.match_date = d.match_date

LEFT JOIN {{ ref('dim_team') }} AS home
    ON m.home_team = home.team_name

LEFT JOIN {{ ref('dim_team') }} AS away
    ON m.away_team = away.team_name

LEFT JOIN {{ ref('dim_tournament') }} AS t
    ON m.tournament_name = t.tournament_name

LEFT JOIN {{ ref('dim_location') }} AS l
    ON m.city IS NOT DISTINCT FROM l.city
   AND m.host_country IS NOT DISTINCT FROM l.host_country

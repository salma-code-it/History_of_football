-- Vérification de la cohérence des événements de buts.
-- Les matchs incomplets ne doivent pas être rejetés simplement parce que certains buts ne sont pas enregistrés.

SELECT
    match_key,match_date,home_team,away_team,
    home_score,away_score,
    goals_total,
    goals_credited_home,
    goals_credited_away,
    goals_with_unknown_scoring_side,
    goal_data_status,
    home_score - goals_credited_home AS home_goal_difference,
    away_score - goals_credited_away AS away_goal_difference,
    (home_score + away_score) - goals_total AS missing_or_excess_goals
FROM {{ ref('int_match_goals') }}

WHERE

    -- Les buts attribués ne peuvent pas dépasser le score officiel de chaque équipe.
    goals_credited_home > home_score OR goals_credited_away > away_score

    -- Le total des événements ne peut pas dépasser le total des buts du score officiel.
    OR goals_total > home_score + away_score

    -- Si le match est déclaré complet, les deux scores doivent être correctement réconciliés.
    OR (
        goal_data_status = 'Complete'
        AND (
            goals_credited_home <> home_score
            OR goals_credited_away <> away_score
            OR goals_with_unknown_scoring_side > 0
        )
    )
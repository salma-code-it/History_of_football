select
    {{ dbt_utils.generate_surrogate_key(['goal_type']) }} as goal_type_key,
    goal_type,
    is_penalty,
    is_own_goal
from (
    values
        ('Regular goal', false, false),
        ('Penalty',      true,  false),
        ('Own goal',     false, true),
        ('Unknown',      false, false)
) as t(goal_type, is_penalty, is_own_goal)
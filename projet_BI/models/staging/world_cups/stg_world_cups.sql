-- stg_world_cups : 1 ligne = 1 édition de la Coupe du monde masculine
with source as (select * from {{ source('raw', 'raw_world_cups') }}),

cleaned as (

    select
        try_cast(trim("Year") as integer)                   as world_cup_year,
        nullif(trim("Country"), '')                         as host_country,
        nullif(trim("Winner"), '')                          as winner,
        nullif(trim("Runners-Up"), '')                      as runner_up,
        nullif(trim("Third"), '')                           as third_place,
        nullif(trim("Fourth"), '')                          as fourth_place,
        try_cast(trim("GoalsScored") as integer)            as goals_scored,
        try_cast(trim("QualifiedTeams") as integer)         as qualified_teams,
        try_cast(trim("MatchesPlayed") as integer)          as matches_played,
        -- "1.045.246" -> 1045246 : on garde uniquement les chiffres
        try_cast(
            nullif(regexp_replace(trim("Attendance"), '[^0-9]', '', 'g'), '')
            as bigint
        )                                                   as attendance
    from source

),

numbered as (

    select
        *,
        row_number() over (
            partition by world_cup_year
            order by host_country
        ) as dup_seq
    from cleaned

),

deduplicated as (

    -- Une seule ligne par édition
    select * from numbered
    where dup_seq = 1

),

validated as (

    select * from deduplicated
    where world_cup_year is not null
      and world_cup_year >= 1930
      and world_cup_year <= extract(year from current_date)
      and host_country is not null
      and (goals_scored is null or goals_scored >= 0)
      and (matches_played is null or matches_played > 0)
      and (winner is null or runner_up is null or winner <> runner_up)

)

select
    md5(cast(world_cup_year as varchar))    as world_cup_id,
    world_cup_year,
    host_country,
    winner,
    runner_up,
    third_place,
    fourth_place,
    goals_scored,
    qualified_teams,
    matches_played,
    attendance
from validated

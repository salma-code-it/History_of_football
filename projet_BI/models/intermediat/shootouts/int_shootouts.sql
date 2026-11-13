-- int_shootouts : 1 ligne = 1 séance de tirs au but, rattachée au match de results
with shootouts as (

    select * from {{ ref('stg_shootouts') }}

),

matches as (

    select
        match_key, match_date, home_team, away_team,
        home_score, away_score,
        tournament_name, tournament_category, tournament_stage,
        match_result

    from {{ ref('int_match_results') }}

    -- Évite les rattachements ambigus (même date, mêmes équipes)
    qualify count(*) over (partition by match_date, home_team, away_team) = 1

),

joined as (

    select
        s.shootout_id,
        m.match_key,
        s.match_date,
        cast(extract(year from s.match_date) as integer)                      as match_year,
        cast(floor(extract(year from s.match_date) / 10) * 10 as integer)     as match_decade,

        s.home_team,
        s.away_team,

        s.winner,
        case when s.winner = s.home_team then s.away_team else s.home_team end as loser,
        case when s.winner = s.home_team then 'Home' else 'Away' end           as winner_side,

        s.first_shooter,
        case
            when s.first_shooter is null then 'Unknown'
            when s.first_shooter = s.home_team then 'Home'
            else 'Away'
        end                                                                    as first_shooter_side,
        case
            when s.first_shooter is null then null
            when s.first_shooter = s.winner then true
            else false
        end                                                                    as first_shooter_won,

        -- Score officiel du match (temps de jeu, sans tirs au but)
        m.home_score,
        m.away_score,
        m.match_result                                                         as regulation_result,
        case
            when m.match_key is null then null
            when m.home_score = m.away_score then true
            else false
        end                                                                    as is_regulation_draw,

        m.tournament_name,
        m.tournament_category,
        m.tournament_stage,

        case when m.match_key is not null then 'Matched' else 'Unmatched' end  as match_link_status

    from shootouts s
    left join matches m
        on s.match_date = m.match_date
       and s.home_team  = m.home_team
       and s.away_team  = m.away_team

)

select
    *,
    case
        when match_link_status = 'Unmatched'  then 'Match not found in results'
        when is_regulation_draw = false       then 'Not a draw in results'
        else 'Consistent'
    end as shootout_data_status

from joined

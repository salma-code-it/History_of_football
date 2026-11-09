with matches as (

    select * from {{ ref('stg_results') }}

),

classified as (

    select

        match_key,

        match_date,

        cast(extract(year from match_date)as integer) as match_year,

        cast((floor(extract(year from match_date) / 10) * 10) AS INTEGER) as match_decade,

        home_team,
        away_team,

        home_score,
        away_score,

        tournament as tournament_name,

        city,

        country as host_country,

        neutral as is_neutral,

        home_score + away_score as total_goals,

        home_score - away_score as goal_difference,

        case
            when home_score > away_score then 'Home Win'
            when home_score < away_score then 'Away Win'
            else 'Draw'
        end as match_result,

        case
            when lower(trim(tournament)) like '%friendly%'
                then 'Friendly matches'

            when lower(tournament) like '%qualification%'
                 and lower(tournament) like '%world cup%'
                 and lower(tournament) not like '%conifa%'
                then 'World Cup qualifications'

            when lower(tournament) like '%qualification%'
                 and (
                     lower(tournament) like '%euro%'
                     or lower(tournament) like '%european%'
                     or lower(tournament) like '%uefa%'
                 )
                then 'European qualifications'

            when lower(tournament) like '%qualification%'
                 and (
                     lower(tournament) like '%asian%'
                     or lower(tournament) like '%afc%'
                 )
                then 'Asian qualifications'

            when lower(tournament) like '%qualification%'
                 and (
                     lower(tournament) like '%africa%'
                 )
                then 'African qualifications'

            when lower(tournament) like '%qualification%'
                 and (
                     lower(tournament) like '%concacaf%'
                     or lower(tournament) like '%central american%'
                     or lower(tournament) like '%gold cup%'
                 )
                then 'CONCACAF qualifications'

            when lower(tournament) like '%qualification%'
                 and (
                     lower(tournament) like '%conmebol%'
                     or lower(tournament) like '%copa america%'
                     or lower(tournament) like '%copa américa%'
                 )
                then 'South American qualifications'

            when lower(tournament) like '%conifa%'
                 or lower(tournament) like '%viva world cup%'
                then 'CONIFA competitions'

            when lower(tournament) like '%fifi wild cup%'
                then 'Alternative international competitions'

            when lower(tournament) like '%confederations cup%'
                 or lower(tournament) like '%fifa series%'
                then 'International FIFA competitions'

            when lower(tournament) like '%newton%'
                 or lower(tournament) like '%roca%'
                 or lower(tournament) like '%rio branco%'
                 or lower(tournament) like '%oswaldo cruz%'
                 or lower(tournament) like '%artigas%'
                 or lower(tournament) like '%paz del chaco%'
                 or lower(tournament) like '%lipton%'
                 or lower(tournament) like '%chevallier boutell%'
                 or lower(tournament) like '%copa carlos d%ttborn%'
                 or lower(tournament) like '%juan pinto durán%'
                 or lower(tournament) like '%premio honor%'
                then 'South American historical competitions'

            when lower(tournament) like '%east asian%'
                 or lower(tournament) like '%southeast asian%'
                 or lower(tournament) like '%south asian%'
                 or lower(tournament) like '%asean%'
                 or lower(tournament) like '%eaff%'
                 or lower(tournament) like '%aff %'
                then 'Asian regional competitions'

            when lower(tournament) like '%cosafa%'
                 or lower(tournament) like '%uniffac%'
                 or lower(tournament) like '%udeac%'
                 or lower(tournament) like '%u deac%'
                 or lower(tournament) like '%west african%'
                 or lower(tournament) like '%amílcar%'
                 or lower(tournament) like '%nile basin%'
                 or lower(tournament) like '%ceca%fa%'
                then 'African regional competitions'

            when lower(tournament) like '%arab cup%'
                 or lower(tournament) like '%waff%'
                 or lower(tournament) like '%palestine cup%'
                 or lower(tournament) like '%palestine international%'
                 or lower(tournament) like '%gulf cup%'
                then 'Arab competitions'

            when lower(tournament) like '%balkan cup%'
                 or lower(tournament) like '%nordic championship%'
                 or lower(tournament) like '%baltic cup%'
                then 'European regional competitions'

            when lower(tournament) like '%central european%'
                 or lower(tournament) like '%british home championship%'
                then 'European historical competitions'

            when lower(tournament) like '%island games%'
                 or lower(tournament) like '%indian ocean island games%'
                then 'Island competitions'

            when lower(tournament) like '%caribbean%'
                 or lower(tournament) like '%cfu%'
                 or lower(tournament) like '%windward islands%'
                then 'Caribbean competitions'

            when lower(tournament) like '%oceania%'
                 or lower(tournament) like '%pacific%'
                 or lower(tournament) like '%melanesia%'
                 or lower(tournament) like '%south pacific%'
                 or lower(tournament) like '%polynesia%'
                then 'Oceania competitions'

            when lower(tournament) like '%copa américa%'
                 or lower(tournament) like '%copa america%'
                 or lower(tournament) like '%conmebol%'
                then 'South American competitions'

            when lower(tournament) like '%african cup of nations%'
                 or lower(tournament) like '%african friendship games%'
                 or lower(tournament) like '%african games%'
                 or lower(tournament) like '%africa%'
                then 'African competitions'

            when lower(tournament) like '%uefa%'
                 or lower(tournament) like '%euro%'
                 or lower(tournament) like '%european%'
                then 'European competitions'
            when lower(tournament) like '%afro-asian%'
                then 'Multi-sport games'
            when lower(tournament) like '%asian cup%'
                 or lower(tournament) like '%asian games%'
                 or lower(tournament) like '%asian%'
                 or lower(tournament) like '%afc%'
                then 'Asian competitions'

            when lower(tournament) like '%central american%'
                 or lower(tournament) like '%gold cup%'
                 or lower(tournament) like '%concacaf%'
                 or lower(tournament) like '%conca%f%'
                 or lower(tournament) like '%uncaf%'
                 or lower(tournament) like '%cccf%'
                then 'CONCACAF competitions'

            when lower(tournament) = 'fifa world cup'
                then 'World Cup'

            when lower(tournament) like '%world cup%'
                then 'World Cup related'

            when lower(tournament) like '%intercontinental cup%'
                then 'International competitions'

            when lower(tournament) like '%olympic%'
                 or lower(tournament) like '%bolivarian%'
                 or lower(tournament) like '%afro-asian%'
                 or lower(tournament) like '%inter-allied%'
                 or lower(tournament) like '%inter games%'
                 or lower(tournament) like '%games%'
                then 'Multi-sport games'

            when lower(tournament) like '%friendship%'
                then 'International friendship tournaments'

            when lower(tournament) like '%independence cup%'
                then 'National celebration tournaments'

            when lower(tournament) like '%anniversary%'
                then 'Anniversary tournaments'

            when lower(tournament) like '%international tournament%'
                 or lower(tournament) like '%international championship%'
                 or lower(tournament) like '%international cup%'
                 or lower(tournament) like '%president%'
                 or lower(tournament) like '%prime minister%'
                then 'International tournaments'

            when lower(tournament) like '%cup%'
                then 'Other cup competitions'

            when lower(tournament) like '%championship%'
                then 'Other championship competitions'

            when lower(tournament) like '%tournament%'
                then 'Other tournaments'

            when lower(tournament) like '%series%'
                then 'International series'

                        when lower(tournament) like '%copa bernardo%'
                 or lower(tournament) like '%copa del pac%'
                 or lower(tournament) like '%copa f%lix bogado%'
                 or lower(tournament) like '%copa ram%n castilla%'
                 or lower(tournament) like '%copa confraternidad%'
                 or lower(tournament) like '%superclásico de las am%'
                then 'South American historical competitions'

            when lower(tournament) like '%mukuru%'
                 or lower(tournament) like '%coppée%'
                then 'African regional competitions'

            when lower(tournament) like '%muratti%'
                then 'European regional competitions'

            when lower(tournament) like '%outre-mer%'
                then 'Island competitions'

            when lower(tournament) like '%skn football festival%'
                then 'Caribbean competitions'

            when lower(tournament) like '%ganefo%'
                then 'Multi-sport games'

            when lower(tournament) like '%the other final%'
                then 'Alternative international competitions'

            when lower(tournament) like '%mundialito%'
                 or lower(tournament) like '%tournoi de france%'
                 or lower(tournament) like '%soccer ashes%'
                 or lower(tournament) like '%taça das nações%'
                 or lower(tournament) like '%canadian shield%'
                then 'International tournaments'

            else 'Other international competitions'

        end as tournament_category,

        case
            when lower(trim(tournament)) like '%friendly%'
                then 'Friendly'

            when lower(tournament) like '%qualification%'
                then 'Qualification'

            else 'Final tournament / competition'
        end as tournament_stage,

        case
            when lower(trim(tournament)) like '%friendly%'
                then true
            else false
        end as is_friendly,

        case
            when home_score > away_score then 1
            else 0
        end as home_win_flag,

        case
            when away_score > home_score then 1
            else 0
        end as away_win_flag,

        case
            when home_score = away_score then 1
            else 0
        end as draw_flag

    from matches

)

select * from classified
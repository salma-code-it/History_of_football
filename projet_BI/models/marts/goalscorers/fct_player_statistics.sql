-- fct_player_statistics.sql (grain : un joueur)
select * from {{ ref('int_player_goals') }}
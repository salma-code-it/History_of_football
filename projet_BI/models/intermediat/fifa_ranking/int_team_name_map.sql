-- int_team_name_map : nom source -> nom utilisé dans results
with manual_map as (
    select * from (values
        ('USA',                           'United States'),
        ('IR Iran',                       'Iran'),
        ('Korea Republic',                'South Korea'),
        ('Korea DPR',                     'North Korea'),
        ('China PR',                      'China'),
        ('Côte d''Ivoire',                'Ivory Coast'),
        ('Brunei Darussalam',             'Brunei'),
        ('Cape Verde Islands',            'Cape Verde'),
        ('Cabo Verde',                    'Cape Verde'),
        ('Congo DR',                      'DR Congo'),
        ('Chinese Taipei',                'Taiwan'),
        ('Kyrgyz Republic',               'Kyrgyzstan'),
        ('St. Kitts and Nevis',           'Saint Kitts and Nevis'),
        ('St. Lucia',                     'Saint Lucia'),
        ('St. Vincent and the Grenadines','Saint Vincent and the Grenadines'),
        ('Türkiye',                       'Turkey'),
        ('Timor-Leste',                   'East Timor'),
        ('US Virgin Islands',             'United States Virgin Islands'),
        ('Germany FR',                    'Germany'),
        ('Germany DR',                    'German DR'),
        -- Ajouts : noms exacts de votre requête 1 (sans point)
        ('St Kitts and Nevis',            'Saint Kitts and Nevis'),
        ('St Lucia',                      'Saint Lucia'),
        ('St Vincent and the Grenadines', 'Saint Vincent and the Grenadines'),
        ('The Gambia',                    'Gambia'),
        ('Czechia',                       'Czech Republic'),
        ('Sao Tome and Principe',         'São Tomé and Príncipe'),
        ('Curacao',                       'Curaçao'),
        ('Zaire',                         'DR Congo')
    ) as t(source_name, standard_name)
),

former as (
    select former_name as source_name, current_name as standard_name
    from {{ ref('stg_former_names') }}
    where former_name not in (select source_name from manual_map)
    qualify row_number() over (partition by former_name order by end_date desc) = 1
)

select * from manual_map
union all
select * from former
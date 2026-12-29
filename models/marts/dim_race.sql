SELECT
    race_id,
    season_year,
    round_number,
    race_name,
    circuit_id,
    race_date,
    TO_CHAR(race_date, 'YYYYMMDD')::INT AS race_date_key,
    race_time,
    has_sprint,
    sprint_date,
    sprint_time,
    source_url
FROM {{ ref('stg_races') }}

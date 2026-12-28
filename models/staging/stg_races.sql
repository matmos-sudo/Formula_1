with source as (
    select * from {{ source('bronze', 'races') }}
),

cleaned as (
    select
        "raceId"::integer as race_id,
        "year"::integer as season_year,
        "round"::integer as round_number,
        "circuitId"::integer as circuit_id,
        nullif(btrim("name"), '\N') as race_name,
        nullif(btrim("date"), '\N')::date as race_date,
        nullif(btrim("time"), '\N')::time as race_time,
        nullif(btrim("url"), '\N') as source_url,
        nullif(btrim("fp1_date"), '\N')::date as fp1_date,
        nullif(btrim("fp1_time"), '\N')::time as fp1_time,
        nullif(btrim("fp2_date"), '\N')::date as fp2_date,
        nullif(btrim("fp2_time"), '\N')::time as fp2_time,
        nullif(btrim("fp3_date"), '\N')::date as fp3_date,
        nullif(btrim("fp3_time"), '\N')::time as fp3_time,
        nullif(btrim("quali_date"), '\N')::date as quali_date,
        nullif(btrim("quali_time"), '\N')::time as quali_time,
        nullif(btrim("sprint_date"), '\N')::date as sprint_date,
        nullif(btrim("sprint_time"), '\N')::time as sprint_time,
        (nullif(btrim("sprint_date"), '\N') is not null) as has_sprint
    from source
)

select * from cleaned


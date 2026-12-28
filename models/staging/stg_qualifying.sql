with source as (
    select * from {{ source('bronze', 'qualifying') }}
),

cleaned as (
    select
        "qualifyId"::integer as qualify_id,
        "raceId"::integer as race_id,
        "driverId"::integer as driver_id,
        "constructorId"::integer as constructor_id,
        nullif(btrim("number"), '\N')::integer as car_number,
        nullif(btrim("position"), '\N')::integer as qualifying_position,
        nullif(btrim("q1"), '\N') as q1_time_text,
        nullif(btrim("q2"), '\N') as q2_time_text,
        nullif(btrim("q3"), '\N') as q3_time_text
    from source
)

select * from cleaned


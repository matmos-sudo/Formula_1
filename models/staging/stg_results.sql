with source as (
    select * from {{ source('bronze', 'results') }}
),

cleaned as (
    select
        "resultId"::integer as result_id,
        "raceId"::integer as race_id,
        "driverId"::integer as driver_id,
        "constructorId"::integer as constructor_id,
        nullif(btrim("number"), '\N')::integer as car_number,
        nullif(btrim("grid"), '\N')::integer as grid_position,
        nullif(btrim("position"), '\N')::integer as finish_position,
        nullif(btrim("positionText"), '\N') as position_text,
        nullif(btrim("positionOrder"), '\N')::integer as position_order,
        nullif(btrim("points"), '\N')::numeric(6, 2) as points,
        nullif(btrim("laps"), '\N')::integer as laps,
        nullif(btrim("time"), '\N') as time_text,
        nullif(btrim("milliseconds"), '\N')::integer as race_time_ms,
        nullif(btrim("fastestLap"), '\N')::integer as fastest_lap_number,
        nullif(btrim("rank"), '\N')::integer as fastest_lap_rank,
        nullif(btrim("fastestLapTime"), '\N') as fastest_lap_time_text,
        nullif(btrim("fastestLapSpeed"), '\N')::numeric(7, 3) as fastest_lap_speed_kph,
        "statusId"::integer as status_id,
        (nullif(btrim("positionText"), '\N') ~ '^[0-9]+$') as is_classified
    from source
)

select * from cleaned


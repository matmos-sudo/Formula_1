with source as (
    select * from {{ source('bronze', 'pit_stops') }}
),

cleaned as (
    select
        "raceId"::integer as race_id,
        "driverId"::integer as driver_id,
        "stop"::integer as stop_number,
        "lap"::integer as lap_number,
        nullif(btrim("time"), '\N')::time as pit_time,
        nullif(btrim("duration"), '\N')::numeric(10, 3) as duration_seconds,
        nullif(btrim("milliseconds"), '\N')::integer as duration_ms
    from source
)

select * from cleaned


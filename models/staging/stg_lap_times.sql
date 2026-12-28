with source as (
    select * from {{ source('bronze', 'lap_times') }}
),

cleaned as (
    select
        "raceId"::integer as race_id,
        "driverId"::integer as driver_id,
        "lap"::integer as lap_number,
        nullif(btrim("position"), '\N')::integer as lap_position,
        nullif(btrim("time"), '\N') as lap_time_text,
        nullif(btrim("milliseconds"), '\N')::integer as lap_time_ms
    from source
)

select * from cleaned


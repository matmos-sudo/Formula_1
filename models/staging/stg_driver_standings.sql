with source as (
    select * from {{ source('bronze', 'driver_standings') }}
),

cleaned as (
    select
        "driverStandingsId"::integer as driver_standings_id,
        "raceId"::integer as race_id,
        "driverId"::integer as driver_id,
        nullif(btrim("points"), '\N')::numeric(7, 2) as points,
        nullif(btrim("position"), '\N')::integer as standing_position,
        nullif(btrim("positionText"), '\N') as position_text,
        nullif(btrim("wins"), '\N')::integer as wins
    from source
)

select * from cleaned


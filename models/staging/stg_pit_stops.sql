SELECT
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "stop"::INT AS stop_number,
    "lap"::INT AS lap_number,
    NULLIF(TRIM("time"), '\N')::TIME AS pit_time,
    NULLIF(TRIM("duration"), '\N')::NUMERIC(10, 3) AS duration_seconds,
    NULLIF(TRIM("milliseconds"), '\N')::INT AS duration_ms
FROM {{ source('bronze', 'pit_stops') }}

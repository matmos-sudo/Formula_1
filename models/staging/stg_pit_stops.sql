SELECT
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "stop"::INT AS stop_number,
    "lap"::INT AS lap_number,
    TRIM("time")::TIME AS pit_time,
    TRIM("duration")::NUMERIC(10, 3) AS duration_seconds,
    TRIM("milliseconds")::INT AS duration_ms
FROM {{ source('bronze', 'pit_stops') }}

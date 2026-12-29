SELECT
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "lap"::INT AS lap_number,
    TRIM("position")::INT AS lap_position,
    TRIM("time") AS lap_time_text,
    TRIM("milliseconds")::INT AS lap_time_ms
FROM {{ source('bronze', 'lap_times') }}

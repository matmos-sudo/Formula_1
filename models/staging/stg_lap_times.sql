SELECT
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "lap"::INT AS lap_number,
    NULLIF(TRIM("position"), '\N')::INT AS lap_position,
    NULLIF(TRIM("time"), '\N') AS lap_time_text,
    NULLIF(TRIM("milliseconds"), '\N')::INT AS lap_time_ms
FROM {{ source('bronze', 'lap_times') }}

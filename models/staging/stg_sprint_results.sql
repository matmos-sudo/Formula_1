SELECT
    "resultId"::INT AS sprint_result_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "constructorId"::INT AS constructor_id,
    NULLIF(TRIM("number"), '\N')::INT AS car_number,
    NULLIF(TRIM("grid"), '\N')::INT AS grid_position,
    NULLIF(TRIM("position"), '\N')::INT AS finish_position,
    NULLIF(TRIM("positionText"), '\N') AS position_text,
    NULLIF(TRIM("positionOrder"), '\N')::INT AS position_order,
    NULLIF(TRIM("points"), '\N')::NUMERIC(6, 2) AS points,
    NULLIF(TRIM("laps"), '\N')::INT AS laps,
    NULLIF(TRIM("time"), '\N') AS time_text,
    NULLIF(TRIM("milliseconds"), '\N')::INT AS race_time_ms,
    NULLIF(TRIM("fastestLap"), '\N')::INT AS fastest_lap_number,
    NULLIF(TRIM("fastestLapTime"), '\N') AS fastest_lap_time_text,
    "statusId"::INT AS status_id,
    (NULLIF(TRIM("positionText"), '\N') ~ '^[0-9]+$') AS is_classified
FROM {{ source('bronze', 'sprint_results') }}

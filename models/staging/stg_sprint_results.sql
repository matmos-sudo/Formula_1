SELECT
    "resultId"::INT AS sprint_result_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "constructorId"::INT AS constructor_id,
    TRIM("number")::INT AS car_number,
    TRIM("grid")::INT AS grid_position,
    TRIM("position")::INT AS finish_position,
    TRIM("positionText") AS position_text,
    TRIM("positionOrder")::INT AS position_order,
    TRIM("points")::NUMERIC(6, 2) AS points,
    TRIM("laps")::INT AS laps,
    TRIM("time") AS time_text,
    TRIM("milliseconds")::INT AS race_time_ms,
    TRIM("fastestLap")::INT AS fastest_lap_number,
    TRIM("fastestLapTime") AS fastest_lap_time_text,
    "statusId"::INT AS status_id,
    (TRIM("positionText") ~ '^[0-9]+$') AS is_classified
FROM {{ source('bronze', 'sprint_results') }}

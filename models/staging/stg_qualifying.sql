SELECT
    "qualifyId"::INT AS qualify_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "constructorId"::INT AS constructor_id,
    TRIM("number")::INT AS car_number,
    TRIM("position")::INT AS qualifying_position,
    TRIM("q1") AS q1_time_text,
    TRIM("q2") AS q2_time_text,
    TRIM("q3") AS q3_time_text
FROM {{ source('bronze', 'qualifying') }}

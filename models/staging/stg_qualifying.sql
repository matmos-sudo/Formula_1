SELECT
    "qualifyId"::INT AS qualify_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "constructorId"::INT AS constructor_id,
    NULLIF(TRIM("number"), '\N')::INT AS car_number,
    NULLIF(TRIM("position"), '\N')::INT AS qualifying_position,
    NULLIF(TRIM("q1"), '\N') AS q1_time_text,
    NULLIF(TRIM("q2"), '\N') AS q2_time_text,
    NULLIF(TRIM("q3"), '\N') AS q3_time_text
FROM {{ source('bronze', 'qualifying') }}

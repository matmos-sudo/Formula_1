SELECT
    "constructorResultsId"::INT AS constructor_results_id,
    "raceId"::INT AS race_id,
    "constructorId"::INT AS constructor_id,
    TRIM("points")::NUMERIC(7, 2) AS points,
    TRIM("status") AS status_code
FROM {{ source('bronze', 'constructor_results') }}

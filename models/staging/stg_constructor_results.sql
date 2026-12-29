SELECT
    "constructorResultsId"::INT AS constructor_results_id,
    "raceId"::INT AS race_id,
    "constructorId"::INT AS constructor_id,
    NULLIF(TRIM("points"), '\N')::NUMERIC(7, 2) AS points,
    NULLIF(TRIM("status"), '\N') AS status_code
FROM {{ source('bronze', 'constructor_results') }}

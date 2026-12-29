SELECT
    "circuitId"::INT AS circuit_id,
    NULLIF(TRIM("circuitRef"), '\N') AS circuit_ref,
    NULLIF(TRIM("name"), '\N') AS circuit_name,
    NULLIF(TRIM("location"), '\N') AS location,
    NULLIF(TRIM("country"), '\N') AS country,
    NULLIF(TRIM("lat"), '\N')::NUMERIC(10, 6) AS latitude,
    NULLIF(TRIM("lng"), '\N')::NUMERIC(10, 6) AS longitude,
    NULLIF(TRIM("alt"), '\N')::INT AS altitude,
    NULLIF(TRIM("url"), '\N') AS source_url
FROM {{ source('bronze', 'circuits') }}

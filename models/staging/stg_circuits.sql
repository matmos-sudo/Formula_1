SELECT
    "circuitId"::INT AS circuit_id,
    TRIM("circuitRef") AS circuit_ref,
    TRIM("name") AS circuit_name,
    TRIM("location") AS location,
    TRIM("country") AS country,
    TRIM("lat")::NUMERIC(10, 6) AS latitude,
    TRIM("lng")::NUMERIC(10, 6) AS longitude,
    TRIM("alt")::INT AS altitude,
    TRIM("url") AS source_url
FROM {{ source('bronze', 'circuits') }}

SELECT
    "constructorId"::INT AS constructor_id,
    NULLIF(TRIM("constructorRef"), '\N') AS constructor_ref,
    NULLIF(TRIM("name"), '\N') AS constructor_name,
    NULLIF(TRIM("nationality"), '\N') AS nationality,
    NULLIF(TRIM("url"), '\N') AS source_url
FROM {{ source('bronze', 'constructors') }}

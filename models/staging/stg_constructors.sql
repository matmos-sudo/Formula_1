SELECT
    "constructorId"::INT AS constructor_id,
    TRIM("constructorRef") AS constructor_ref,
    TRIM("name") AS constructor_name,
    TRIM("nationality") AS nationality,
    TRIM("url") AS source_url
FROM {{ source('bronze', 'constructors') }}

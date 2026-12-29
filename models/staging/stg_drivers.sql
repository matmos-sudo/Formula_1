SELECT
    "driverId"::INT AS driver_id,
    NULLIF(TRIM("driverRef"), '\N') AS driver_ref,
    NULLIF(TRIM("number"), '\N')::INT AS permanent_number,
    UPPER(NULLIF(TRIM("code"), '\N')) AS driver_code,
    NULLIF(TRIM("forename"), '\N') AS forename,
    NULLIF(TRIM("surname"), '\N') AS surname,
    CONCAT_WS(
        ' ',
        NULLIF(TRIM("forename"), '\N'),
        NULLIF(TRIM("surname"), '\N')
    ) AS full_name,
    NULLIF(TRIM("dob"), '\N')::DATE AS date_of_birth,
    NULLIF(TRIM("nationality"), '\N') AS nationality,
    NULLIF(TRIM("url"), '\N') AS source_url
FROM {{ source('bronze', 'drivers') }}

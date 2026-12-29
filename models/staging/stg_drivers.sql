SELECT
    "driverId"::INT AS driver_id,
    TRIM("driverRef") AS driver_ref,
    TRIM("number")::INT AS permanent_number,
    UPPER(TRIM("code")) AS driver_code,
    TRIM("forename") AS forename,
    TRIM("surname") AS surname,
    CONCAT_WS(
        ' ',
        TRIM("forename"),
        TRIM("surname")
    ) AS full_name,
    TRIM("dob")::DATE AS date_of_birth,
    TRIM("nationality") AS nationality,
    TRIM("url") AS source_url
FROM {{ source('bronze', 'drivers') }}

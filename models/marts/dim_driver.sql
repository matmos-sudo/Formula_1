SELECT
    MD5('driver|' || driver_id::TEXT) AS driver_key,
    driver_id,
    driver_ref,
    CONCAT_WS(' ', forename, surname) AS driver_name,
    forename,
    surname,
    driver_code,
    permanent_number,
    date_of_birth,
    nationality,
    source_url
FROM {{ ref('stg_drivers') }}

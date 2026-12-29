SELECT
    "statusId"::INT AS status_id,
    NULLIF(TRIM("status"), '\N') AS status_name
FROM {{ source('bronze', 'status') }}

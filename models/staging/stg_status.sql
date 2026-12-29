SELECT
    "statusId"::INT AS status_id,
    TRIM("status") AS status_name
FROM {{ source('bronze', 'status') }}

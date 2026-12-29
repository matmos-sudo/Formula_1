SELECT
    status_id,
    status_name
FROM {{ ref('stg_status') }}

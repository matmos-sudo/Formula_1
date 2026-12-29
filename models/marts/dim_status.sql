SELECT
    MD5('status|' || status_id::TEXT) AS status_key,
    status_id,
    status_name
FROM {{ ref('stg_status') }}

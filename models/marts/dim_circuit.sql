SELECT
    MD5('circuit|' || circuit_id::TEXT) AS circuit_key,
    circuit_id,
    circuit_ref,
    circuit_name,
    location,
    country,
    latitude,
    longitude,
    altitude,
    source_url
FROM {{ ref('stg_circuits') }}

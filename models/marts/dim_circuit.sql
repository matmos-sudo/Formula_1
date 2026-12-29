SELECT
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

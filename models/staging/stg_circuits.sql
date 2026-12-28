with source as (
    select * from {{ source('bronze', 'circuits') }}
),

cleaned as (
    select
        "circuitId"::integer as circuit_id,
        nullif(btrim("circuitRef"), '\N') as circuit_ref,
        nullif(btrim("name"), '\N') as circuit_name,
        nullif(btrim("location"), '\N') as location,
        nullif(btrim("country"), '\N') as country,
        nullif(btrim("lat"), '\N')::numeric(10, 6) as latitude,
        nullif(btrim("lng"), '\N')::numeric(10, 6) as longitude,
        nullif(btrim("alt"), '\N')::integer as altitude,
        nullif(btrim("url"), '\N') as source_url
    from source
)

select * from cleaned


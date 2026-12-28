with source as (
    select * from {{ source('bronze', 'constructor_results') }}
),

cleaned as (
    select
        "constructorResultsId"::integer as constructor_results_id,
        "raceId"::integer as race_id,
        "constructorId"::integer as constructor_id,
        nullif(btrim("points"), '\N')::numeric(7, 2) as points,
        nullif(btrim("status"), '\N') as status_code
    from source
)

select * from cleaned


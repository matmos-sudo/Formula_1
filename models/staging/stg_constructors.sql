with source as (
    select * from {{ source('bronze', 'constructors') }}
),

cleaned as (
    select
        "constructorId"::integer as constructor_id,
        nullif(btrim("constructorRef"), '\N') as constructor_ref,
        nullif(btrim("name"), '\N') as constructor_name,
        nullif(btrim("nationality"), '\N') as nationality,
        nullif(btrim("url"), '\N') as source_url
    from source
)

select * from cleaned


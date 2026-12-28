with source as (
    select * from {{ source('bronze', 'status') }}
),

cleaned as (
    select
        "statusId"::integer as status_id,
        nullif(btrim("status"), '\N') as status_name
    from source
)

select * from cleaned


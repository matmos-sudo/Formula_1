with source as (
    select * from {{ source('bronze', 'drivers') }}
),

cleaned as (
    select
        "driverId"::integer as driver_id,
        nullif(btrim("driverRef"), '\N') as driver_ref,
        nullif(btrim("number"), '\N')::integer as permanent_number,
        upper(nullif(btrim("code"), '\N')) as driver_code,
        nullif(btrim("forename"), '\N') as forename,
        nullif(btrim("surname"), '\N') as surname,
        concat_ws(
            ' ',
            nullif(btrim("forename"), '\N'),
            nullif(btrim("surname"), '\N')
        ) as full_name,
        nullif(btrim("dob"), '\N')::date as date_of_birth,
        nullif(btrim("nationality"), '\N') as nationality,
        nullif(btrim("url"), '\N') as source_url
    from source
)

select * from cleaned


with source as (
    select * from {{ source('bronze', 'seasons') }}
),

cleaned as (
    select
        "year"::integer as season_year,
        nullif(btrim("url"), '\N') as source_url
    from source
)

select * from cleaned


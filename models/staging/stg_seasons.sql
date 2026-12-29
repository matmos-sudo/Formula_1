SELECT
    "year"::INT AS season_year,
    TRIM("url") AS source_url
FROM {{ source('bronze', 'seasons') }}

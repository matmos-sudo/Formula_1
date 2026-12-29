SELECT
    "year"::INT AS season_year,
    NULLIF(TRIM("url"), '\N') AS source_url
FROM {{ source('bronze', 'seasons') }}

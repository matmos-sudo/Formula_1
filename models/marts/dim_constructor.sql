SELECT
    constructor_id,
    constructor_ref,
    constructor_name,
    nationality,
    source_url
FROM {{ ref('stg_constructors') }}

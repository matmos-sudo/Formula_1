SELECT
    MD5('constructor|' || constructor_id::TEXT) AS constructor_key,
    constructor_id,
    constructor_ref,
    constructor_name,
    nationality,
    source_url
FROM {{ ref('stg_constructors') }}

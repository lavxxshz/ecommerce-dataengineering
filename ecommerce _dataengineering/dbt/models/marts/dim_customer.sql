{{
    config(
        materialized='table',
        schema='analytics'
    )
}}

SELECT
    customer_key,
    customer_id,
    first_name,
    last_name,
    full_name,
    email,
    city,
    state,
    country,
    signup_date,
    CURRENT_TIMESTAMP as created_at,
    CURRENT_TIMESTAMP as updated_at
FROM {{ ref('stg_customers') }}

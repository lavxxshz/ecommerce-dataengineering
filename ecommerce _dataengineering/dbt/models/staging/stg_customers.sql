{{
    config(
        materialized='view'
    )
}}

SELECT
    customer_key,
    customer_id,
    first_name,
    last_name,
    CONCAT(first_name, ' ', last_name) as full_name,
    email,
    city,
    state,
    country,
    signup_date,
    created_at,
    updated_at
FROM {{ source('staging', 'customers') }}

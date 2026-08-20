{{
    config(
        materialized='view'
    )
}}

SELECT
    order_key,
    order_id,
    customer_id,
    order_date,
    order_status,
    payment_method,
    shipping_address,
    created_at,
    updated_at
FROM {{ source('staging', 'orders') }}

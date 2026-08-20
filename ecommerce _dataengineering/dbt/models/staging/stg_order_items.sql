{{
    config(
        materialized='view'
    )
}}

SELECT
    order_item_key,
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount,
    ROUND(unit_price * quantity, 2) as subtotal,
    ROUND(unit_price * quantity * discount / 100, 2) as discount_amount,
    ROUND(unit_price * quantity * (1 - discount / 100), 2) as total_amount,
    created_at,
    updated_at
FROM {{ source('staging', 'order_items') }}

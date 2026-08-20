{{
    config(
        materialized='view'
    )
}}

SELECT
    product_key,
    product_id,
    product_name,
    category,
    subcategory,
    price,
    cost,
    ROUND(((price - cost) / NULLIF(price, 0)) * 100, 2) as profit_margin,
    stock_quantity,
    created_at,
    updated_at
FROM {{ source('staging', 'products') }}

{{
    config(
        materialized='table',
        schema='analytics'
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
    profit_margin,
    CURRENT_TIMESTAMP as created_at,
    CURRENT_TIMESTAMP as updated_at
FROM {{ ref('stg_products') }}

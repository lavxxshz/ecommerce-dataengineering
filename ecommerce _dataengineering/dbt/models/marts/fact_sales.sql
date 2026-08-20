{{
    config(
        materialized='table',
        schema='analytics'
    )
}}

WITH order_items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

dates AS (
    SELECT * FROM {{ ref('dim_date') }}
)

SELECT
    oi.order_item_id as sales_key,
    oi.order_id,
    oi.order_item_id,
    c.customer_key,
    p.product_key,
    d.date_key,
    oi.quantity,
    oi.unit_price,
    oi.discount as discount_percent,
    oi.discount_amount,
    oi.total_amount as revenue,
    ROUND(p.cost * oi.quantity, 2) as cost,
    ROUND(oi.total_amount - (p.cost * oi.quantity), 2) as profit,
    CURRENT_TIMESTAMP as created_at
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN dates d ON o.order_date = d.date

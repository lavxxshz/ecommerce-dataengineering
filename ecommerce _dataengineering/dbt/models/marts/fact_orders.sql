{{
    config(
        materialized='table',
        schema='analytics'
    )
}}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

order_items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
),

payments AS (
    SELECT * FROM {{ source('staging', 'payments') }}
),

shipments AS (
    SELECT * FROM {{ source('staging', 'shipments') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

dates AS (
    SELECT * FROM {{ ref('dim_date') }}
),

order_aggregates AS (
    SELECT
        order_id,
        COUNT(*) as total_items,
        SUM(quantity) as total_quantity,
        SUM(subtotal) as subtotal,
        SUM(discount_amount) as total_discount,
        SUM(total_amount) as total_amount
    FROM order_items
    GROUP BY order_id
)

SELECT
    o.order_id as order_key,
    o.order_id,
    c.customer_key,
    d.date_key,
    o.order_status,
    o.payment_method,
    p.payment_status,
    s.shipping_status,
    oa.total_items,
    oa.total_quantity,
    oa.subtotal,
    oa.total_discount,
    oa.total_amount,
    0 as total_cost,
    0 as total_profit,
    CASE 
        WHEN s.shipped_date IS NOT NULL THEN s.shipped_date - o.order_date
        ELSE NULL
    END as days_to_ship,
    CASE 
        WHEN s.delivered_date IS NOT NULL THEN s.delivered_date - o.order_date
        ELSE NULL
    END as days_to_deliver,
    CURRENT_TIMESTAMP as created_at
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN dates d ON o.order_date = d.date
LEFT JOIN order_aggregates oa ON o.order_id = oa.order_id
LEFT JOIN payments p ON o.order_id = p.order_id
LEFT JOIN shipments s ON o.order_id = s.order_id

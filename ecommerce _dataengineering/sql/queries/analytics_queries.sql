-- E-Commerce Analytics Queries

-- 1. Total Revenue
SELECT 
    SUM(revenue) as total_revenue,
    SUM(profit) as total_profit,
    COUNT(DISTINCT order_id) as total_orders,
    COUNT(*) as total_items_sold
FROM analytics.fact_sales;

-- 2. Monthly Revenue Trend
SELECT 
    d.year,
    d.month,
    d.month_name,
    SUM(f.revenue) as monthly_revenue,
    SUM(f.profit) as monthly_profit,
    COUNT(DISTINCT f.order_id) as order_count
FROM analytics.fact_sales f
JOIN analytics.dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- 3. Top 10 Products by Revenue
SELECT 
    p.product_name,
    p.category,
    p.subcategory,
    SUM(f.revenue) as total_revenue,
    SUM(f.profit) as total_profit,
    SUM(f.quantity) as total_quantity_sold
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON f.product_key = p.product_key
GROUP BY p.product_name, p.category, p.subcategory
ORDER BY total_revenue DESC
LIMIT 10;

-- 4. Top 10 Customers by Revenue
SELECT 
    c.full_name,
    c.email,
    c.city,
    c.state,
    c.country,
    SUM(f.revenue) as total_spent,
    COUNT(DISTINCT f.order_id) as order_count,
    AVG(f.revenue) as avg_order_value
FROM analytics.fact_sales f
JOIN analytics.dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.customer_key, c.full_name, c.email, c.city, c.state, c.country
ORDER BY total_spent DESC
LIMIT 10;

-- 5. Revenue by Product Category
SELECT 
    p.category,
    SUM(f.revenue) as total_revenue,
    SUM(f.profit) as total_profit,
    SUM(f.quantity) as total_quantity,
    COUNT(DISTINCT f.order_id) as order_count,
    ROUND(SUM(f.profit) / NULLIF(SUM(f.revenue), 0) * 100, 2) as profit_margin_pct
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;

-- 6. Customer Lifetime Value (Top 20)
SELECT 
    c.customer_id,
    c.full_name,
    c.email,
    c.country,
    MIN(d.date) as first_purchase_date,
    MAX(d.date) as last_purchase_date,
    COUNT(DISTINCT f.order_id) as total_orders,
    SUM(f.revenue) as lifetime_value,
    AVG(f.revenue) as avg_order_value
FROM analytics.fact_sales f
JOIN analytics.dim_customer c ON f.customer_key = c.customer_key
JOIN analytics.dim_date d ON f.date_key = d.date_key
GROUP BY c.customer_id, c.full_name, c.email, c.country
ORDER BY lifetime_value DESC
LIMIT 20;

-- 7. Orders by Status
SELECT 
    order_status,
    COUNT(*) as order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM analytics.fact_orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 8. Payment Method Distribution
SELECT 
    payment_method,
    COUNT(*) as order_count,
    SUM(total_amount) as total_revenue,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM analytics.fact_orders
WHERE payment_method IS NOT NULL
GROUP BY payment_method
ORDER BY order_count DESC;

-- 9. Revenue by Country
SELECT 
    c.country,
    COUNT(DISTINCT c.customer_key) as customer_count,
    COUNT(DISTINCT f.order_id) as order_count,
    SUM(f.revenue) as total_revenue,
    SUM(f.profit) as total_profit
FROM analytics.fact_sales f
JOIN analytics.dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_revenue DESC
LIMIT 15;

-- 10. Daily Sales Performance (Last 30 Days)
SELECT 
    d.date,
    d.day_name,
    SUM(f.revenue) as daily_revenue,
    SUM(f.profit) as daily_profit,
    COUNT(DISTINCT f.order_id) as order_count,
    COUNT(*) as items_sold
FROM analytics.fact_sales f
JOIN analytics.dim_date d ON f.date_key = d.date_key
WHERE d.date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY d.date, d.day_name
ORDER BY d.date DESC;

-- 11. Average Order Value by Month
SELECT 
    d.year,
    d.month_name,
    COUNT(DISTINCT fo.order_id) as order_count,
    SUM(fo.total_amount) as total_revenue,
    ROUND(AVG(fo.total_amount), 2) as avg_order_value
FROM analytics.fact_orders fo
JOIN analytics.dim_date d ON fo.date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- 12. Shipping Performance
SELECT 
    shipping_status,
    COUNT(*) as shipment_count,
    ROUND(AVG(days_to_ship), 2) as avg_days_to_ship,
    ROUND(AVG(days_to_deliver), 2) as avg_days_to_deliver,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM analytics.fact_orders
WHERE shipping_status IS NOT NULL
GROUP BY shipping_status
ORDER BY shipment_count DESC;

-- 13. Product Performance with Profit Margin
SELECT 
    p.product_name,
    p.category,
    p.price,
    p.cost,
    p.profit_margin,
    SUM(f.quantity) as total_sold,
    SUM(f.revenue) as total_revenue,
    SUM(f.profit) as total_profit
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON f.product_key = p.product_key
GROUP BY p.product_key, p.product_name, p.category, p.price, p.cost, p.profit_margin
HAVING SUM(f.quantity) > 10
ORDER BY total_profit DESC
LIMIT 20;

-- 14. Repeat Customers Analysis
WITH customer_order_counts AS (
    SELECT 
        customer_key,
        COUNT(DISTINCT order_id) as order_count
    FROM analytics.fact_sales
    GROUP BY customer_key
)
SELECT 
    CASE 
        WHEN order_count = 1 THEN '1 Order (New)'
        WHEN order_count BETWEEN 2 AND 3 THEN '2-3 Orders'
        WHEN order_count BETWEEN 4 AND 10 THEN '4-10 Orders'
        ELSE '10+ Orders (Loyal)'
    END as customer_segment,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM customer_order_counts
GROUP BY customer_segment
ORDER BY customer_count DESC;

-- 15. Weekend vs Weekday Sales
SELECT 
    CASE WHEN d.is_weekend THEN 'Weekend' ELSE 'Weekday' END as day_type,
    COUNT(DISTINCT f.order_id) as order_count,
    SUM(f.revenue) as total_revenue,
    ROUND(AVG(f.revenue), 2) as avg_transaction_value
FROM analytics.fact_sales f
JOIN analytics.dim_date d ON f.date_key = d.date_key
GROUP BY d.is_weekend
ORDER BY day_type;

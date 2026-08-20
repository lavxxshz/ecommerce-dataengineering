-- Raw layer tables (as-is from source)

CREATE TABLE IF NOT EXISTS raw.customers (
    customer_id INTEGER,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(200),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    signup_date DATE,
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS raw.products (
    product_id INTEGER,
    product_name VARCHAR(300),
    category VARCHAR(100),
    subcategory VARCHAR(100),
    price NUMERIC(10, 2),
    cost NUMERIC(10, 2),
    stock_quantity INTEGER,
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS raw.orders (
    order_id INTEGER,
    customer_id INTEGER,
    order_date DATE,
    order_status VARCHAR(50),
    payment_method VARCHAR(50),
    shipping_address TEXT,
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS raw.order_items (
    order_item_id INTEGER,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    unit_price NUMERIC(10, 2),
    discount NUMERIC(5, 2),
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS raw.payments (
    payment_id INTEGER,
    order_id INTEGER,
    payment_date DATE,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50),
    amount NUMERIC(10, 2),
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS raw.shipments (
    shipment_id INTEGER,
    order_id INTEGER,
    shipped_date DATE,
    delivered_date DATE,
    shipping_status VARCHAR(50),
    shipping_city VARCHAR(100),
    ingestion_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_raw_customers_id ON raw.customers(customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_products_id ON raw.products(product_id);
CREATE INDEX IF NOT EXISTS idx_raw_orders_id ON raw.orders(order_id);
CREATE INDEX IF NOT EXISTS idx_raw_orders_customer ON raw.orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_order_items_order ON raw.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_raw_order_items_product ON raw.order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_raw_payments_order ON raw.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_raw_shipments_order ON raw.shipments(order_id);

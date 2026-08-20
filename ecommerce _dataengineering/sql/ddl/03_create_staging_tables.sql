-- Staging layer tables (cleaned and validated)

CREATE TABLE IF NOT EXISTS staging.customers (
    customer_key SERIAL PRIMARY KEY,
    customer_id INTEGER UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(200) UNIQUE,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100) NOT NULL,
    signup_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.products (
    product_key SERIAL PRIMARY KEY,
    product_id INTEGER UNIQUE NOT NULL,
    product_name VARCHAR(300) NOT NULL,
    category VARCHAR(100) NOT NULL,
    subcategory VARCHAR(100),
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    cost NUMERIC(10, 2) NOT NULL CHECK (cost >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.orders (
    order_key SERIAL PRIMARY KEY,
    order_id INTEGER UNIQUE NOT NULL,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(50) NOT NULL,
    payment_method VARCHAR(50),
    shipping_address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES staging.customers(customer_id)
);

CREATE TABLE IF NOT EXISTS staging.order_items (
    order_item_key SERIAL PRIMARY KEY,
    order_item_id INTEGER UNIQUE NOT NULL,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount NUMERIC(5, 2) DEFAULT 0 CHECK (discount >= 0 AND discount <= 100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order FOREIGN KEY (order_id) REFERENCES staging.orders(order_id),
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES staging.products(product_id)
);

CREATE TABLE IF NOT EXISTS staging.payments (
    payment_key SERIAL PRIMARY KEY,
    payment_id INTEGER UNIQUE NOT NULL,
    order_id INTEGER NOT NULL,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES staging.orders(order_id)
);

CREATE TABLE IF NOT EXISTS staging.shipments (
    shipment_key SERIAL PRIMARY KEY,
    shipment_id INTEGER UNIQUE NOT NULL,
    order_id INTEGER NOT NULL,
    shipped_date DATE,
    delivered_date DATE,
    shipping_status VARCHAR(50) NOT NULL,
    shipping_city VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_shipment_order FOREIGN KEY (order_id) REFERENCES staging.orders(order_id),
    CONSTRAINT check_delivery_date CHECK (delivered_date IS NULL OR delivered_date >= shipped_date)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_staging_orders_customer ON staging.orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_staging_orders_date ON staging.orders(order_date);
CREATE INDEX IF NOT EXISTS idx_staging_order_items_order ON staging.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_staging_order_items_product ON staging.order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_staging_payments_order ON staging.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_staging_shipments_order ON staging.shipments(order_id);

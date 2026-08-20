-- Create schemas for data layers
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- Grant permissions
GRANT ALL ON SCHEMA raw TO ecommerce_user;
GRANT ALL ON SCHEMA staging TO ecommerce_user;
GRANT ALL ON SCHEMA analytics TO ecommerce_user;

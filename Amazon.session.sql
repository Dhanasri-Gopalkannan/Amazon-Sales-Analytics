-- =====================================================
-- AMAZON INDIA SALES ANALYTICS - TABLES + INDEXES + VIEWS
-- Run AFTER: \c amazon_india_sales
-- =====================================================

-- Drop if exists (safe restart)
DROP TABLE IF EXISTS time_dimension, customers, products, transactions CASCADE;

-- 1. TIME DIMENSION
CREATE TABLE time_dimension (
    date_key SERIAL PRIMARY KEY,
    full_date DATE NOT NULL,
    year INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    month INTEGER NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    day INTEGER NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    week INTEGER NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

-- 2. PRODUCTS DIMENSION
CREATE TABLE products (
    product_id VARCHAR(100) PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    subcategory VARCHAR(100),
    brand VARCHAR(100),
    base_price DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. CUSTOMERS DIMENSION
CREATE TABLE customers (
    customer_id VARCHAR(100) PRIMARY KEY,
    customer_name VARCHAR(255),
    customer_segment VARCHAR(50),
    city VARCHAR(100),
    state VARCHAR(50),
    tier_city VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. TRANSACTIONS FACT TABLE (Main Table)
CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    customer_id VARCHAR(100),
    product_id VARCHAR(100),
    product_name VARCHAR(255),
    category VARCHAR(100),
    subcategory VARCHAR(100),
    quantity INTEGER DEFAULT 1,
    selling_price DECIMAL(10,2),
    total_amount DECIMAL(12,2) NOT NULL,
    order_date TIMESTAMP NOT NULL,
    ship_date TIMESTAMP,
    ship_mode VARCHAR(50),
    payment_mode VARCHAR(20),
    city VARCHAR(100),
    state VARCHAR(50),
    region VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. PERFORMANCE INDEXES (Dashboard Speed)
CREATE INDEX idx_trans_date ON transactions(order_date);
CREATE INDEX idx_trans_customer ON transactions(customer_id);
CREATE INDEX idx_trans_product ON transactions(product_id);
CREATE INDEX idx_trans_category ON transactions(category);
CREATE INDEX idx_trans_state ON transactions(state);
CREATE INDEX idx_trans_amount ON transactions(total_amount);

-- 6. DASHBOARD VIEWS (PowerBI Ready)
CREATE OR REPLACE VIEW monthly_revenue AS
SELECT 
    DATE_TRUNC('month', order_date) as month,
    COUNT(DISTINCT order_id) as orders,
    SUM(total_amount) as revenue,
    AVG(total_amount) as avg_order_value
FROM transactions WHERE order_status = 'delivered'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month DESC;

CREATE OR REPLACE VIEW top_products AS
SELECT category, product_name, SUM(total_amount) as revenue,
       SUM(quantity) as units
FROM transactions 
GROUP BY category, product_name
ORDER BY revenue DESC LIMIT 20;

CREATE OR REPLACE VIEW regional_sales AS
SELECT state, region, SUM(total_amount) as revenue,
       COUNT(DISTINCT order_id) as orders
FROM transactions 
GROUP BY state, region
ORDER BY revenue DESC;

-- 7. FINAL OPTIMIZATION
VACUUM ANALYZE transactions;
VACUUM ANALYZE products;
VACUUM ANALYZE customers;

-- 8. VALIDATION
SELECT 
    '✅ SETUP COMPLETE' as status,
    COUNT(*) as total_rows,
    COUNT(DISTINCT order_id) as unique_orders,
    ROUND(SUM(total_amount), 0) as total_revenue_inr,
    MIN(order_date) as first_sale,
    MAX(order_date) as last_sale
FROM transactions;

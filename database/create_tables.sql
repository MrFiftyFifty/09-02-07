-- Table Creation Script for Shoe Sales System
-- This script creates all tables in 3rd Normal Form with proper constraints and indexes

-- Drop tables if they exist (for idempotency)
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS sellers CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS warehouses CASCADE;
DROP TABLE IF EXISTS positions CASCADE;
DROP TABLE IF EXISTS manufacturers CASCADE;
DROP TABLE IF EXISTS categories CASCADE;

-- ============================================
-- LOOKUP TABLES (Independent entities)
-- ============================================

-- Categories Table
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE categories IS 'Shoe categories (e.g., Sports, Casual, Formal)';
COMMENT ON COLUMN categories.category_id IS 'Primary key for categories';
COMMENT ON COLUMN categories.category_name IS 'Name of the shoe category';

-- Manufacturers Table
CREATE TABLE manufacturers (
    manufacturer_id SERIAL PRIMARY KEY,
    manufacturer_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE manufacturers IS 'Shoe manufacturers and brands';
COMMENT ON COLUMN manufacturers.manufacturer_id IS 'Primary key for manufacturers';
COMMENT ON COLUMN manufacturers.manufacturer_name IS 'Name of the manufacturer';

-- Positions Table
CREATE TABLE positions (
    position_id SERIAL PRIMARY KEY,
    position_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE positions IS 'Job positions for sellers';
COMMENT ON COLUMN positions.position_id IS 'Primary key for positions';
COMMENT ON COLUMN positions.position_name IS 'Name of the position';

-- ============================================
-- ENTITY TABLES (Dependent entities)
-- ============================================

-- Products Table
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    category_id INTEGER NOT NULL,
    manufacturer_id INTEGER NOT NULL,
    size INTEGER NOT NULL CHECK (size > 0),
    color VARCHAR(50) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category 
        FOREIGN KEY (category_id) 
        REFERENCES categories(category_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_products_manufacturer 
        FOREIGN KEY (manufacturer_id) 
        REFERENCES manufacturers(manufacturer_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    UNIQUE (product_name, category_id, manufacturer_id, size, color)
);

COMMENT ON TABLE products IS 'Products (shoes) available for sale';
COMMENT ON COLUMN products.product_id IS 'Primary key for products';
COMMENT ON COLUMN products.product_name IS 'Name/model of the shoe';
COMMENT ON COLUMN products.category_id IS 'Foreign key to categories';
COMMENT ON COLUMN products.manufacturer_id IS 'Foreign key to manufacturers';
COMMENT ON COLUMN products.size IS 'Shoe size';
COMMENT ON COLUMN products.color IS 'Shoe color';
COMMENT ON COLUMN products.price IS 'Base price per pair';

-- Create indexes for foreign keys
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_manufacturer_id ON products(manufacturer_id);

-- Customers Table
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(200) NOT NULL,
    customer_email VARCHAR(200) NOT NULL,
    customer_phone BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_customer_contact UNIQUE (customer_email, customer_phone)
);

COMMENT ON TABLE customers IS 'Customer information';
COMMENT ON COLUMN customers.customer_id IS 'Primary key for customers';
COMMENT ON COLUMN customers.customer_name IS 'Full name of the customer';
COMMENT ON COLUMN customers.customer_email IS 'Customer email address';
COMMENT ON COLUMN customers.customer_phone IS 'Customer phone number';

-- Create index for email lookups
CREATE INDEX idx_customers_email ON customers(customer_email);

-- Sellers Table
CREATE TABLE sellers (
    seller_id SERIAL PRIMARY KEY,
    seller_name VARCHAR(200) NOT NULL,
    position_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sellers_position 
        FOREIGN KEY (position_id) 
        REFERENCES positions(position_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    UNIQUE (seller_name, position_id)
);

COMMENT ON TABLE sellers IS 'Sellers working in the company';
COMMENT ON COLUMN sellers.seller_id IS 'Primary key for sellers';
COMMENT ON COLUMN sellers.seller_name IS 'Full name of the seller';
COMMENT ON COLUMN sellers.position_id IS 'Foreign key to positions';

-- Create index for position lookup
CREATE INDEX idx_sellers_position_id ON sellers(position_id);

-- Warehouses Table
CREATE TABLE warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    warehouse_address VARCHAR(200) NOT NULL,
    warehouse_capacity INTEGER NOT NULL CHECK (warehouse_capacity > 0),
    warehouse_shelves INTEGER NOT NULL CHECK (warehouse_shelves > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (warehouse_name, warehouse_address)
);

COMMENT ON TABLE warehouses IS 'Warehouse locations for inventory';
COMMENT ON COLUMN warehouses.warehouse_id IS 'Primary key for warehouses';
COMMENT ON COLUMN warehouses.warehouse_name IS 'Name of the warehouse';
COMMENT ON COLUMN warehouses.warehouse_address IS 'Physical address of the warehouse';
COMMENT ON COLUMN warehouses.warehouse_capacity IS 'Storage capacity';
COMMENT ON COLUMN warehouses.warehouse_shelves IS 'Number of shelves';

-- ============================================
-- TRANSACTION TABLES
-- ============================================

-- Orders Table
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_number INTEGER NOT NULL UNIQUE,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    seller_id INTEGER NOT NULL,
    warehouse_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_customer 
        FOREIGN KEY (customer_id) 
        REFERENCES customers(customer_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_orders_seller 
        FOREIGN KEY (seller_id) 
        REFERENCES sellers(seller_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_orders_warehouse 
        FOREIGN KEY (warehouse_id) 
        REFERENCES warehouses(warehouse_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

COMMENT ON TABLE orders IS 'Customer orders';
COMMENT ON COLUMN orders.order_id IS 'Primary key for orders';
COMMENT ON COLUMN orders.order_number IS 'Business order number';
COMMENT ON COLUMN orders.order_date IS 'Date when order was placed';
COMMENT ON COLUMN orders.customer_id IS 'Foreign key to customers';
COMMENT ON COLUMN orders.seller_id IS 'Foreign key to sellers';
COMMENT ON COLUMN orders.warehouse_id IS 'Foreign key to warehouses (fulfillment location)';

-- Create indexes for foreign keys and date lookups
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_seller_id ON orders(seller_id);
CREATE INDEX idx_orders_warehouse_id ON orders(warehouse_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);

-- Order Items Table
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order_items_order 
        FOREIGN KEY (order_id) 
        REFERENCES orders(order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product 
        FOREIGN KEY (product_id) 
        REFERENCES products(product_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

COMMENT ON TABLE order_items IS 'Line items for each order';
COMMENT ON COLUMN order_items.order_item_id IS 'Primary key for order items';
COMMENT ON COLUMN order_items.order_id IS 'Foreign key to orders';
COMMENT ON COLUMN order_items.product_id IS 'Foreign key to products';
COMMENT ON COLUMN order_items.quantity IS 'Quantity of pairs ordered';
COMMENT ON COLUMN order_items.price IS 'Price per pair at time of order';

-- Create indexes for foreign keys
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- ============================================
-- SUMMARY
-- ============================================

-- Display table creation summary
SELECT 
    'Tables created successfully!' AS status,
    COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema = 'public' 
    AND table_type = 'BASE TABLE';

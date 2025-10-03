-- Data Import Script for Shoe Sales System
-- This script loads data from CSV files into the database
-- CSVs must be loaded in dependency order (parents before children)

-- Set client encoding to UTF-8 for proper character handling
SET client_encoding = 'UTF8';

-- ============================================
-- IMPORT LOOKUP TABLES (No dependencies)
-- ============================================

-- Import Categories
\echo 'Importing categories...'
COPY categories(category_id, category_name)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/categories.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('categories_category_id_seq', (SELECT MAX(category_id) FROM categories));
\echo 'Categories imported successfully!'

-- Import Manufacturers
\echo 'Importing manufacturers...'
COPY manufacturers(manufacturer_id, manufacturer_name)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/manufacturers.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('manufacturers_manufacturer_id_seq', (SELECT MAX(manufacturer_id) FROM manufacturers));
\echo 'Manufacturers imported successfully!'

-- Import Positions
\echo 'Importing positions...'
COPY positions(position_id, position_name)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/positions.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('positions_position_id_seq', (SELECT MAX(position_id) FROM positions));
\echo 'Positions imported successfully!'

-- ============================================
-- IMPORT ENTITY TABLES
-- ============================================

-- Import Products (depends on categories, manufacturers)
\echo 'Importing products...'
COPY products(product_id, product_name, category_id, manufacturer_id, size, color, price)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/products.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('products_product_id_seq', (SELECT MAX(product_id) FROM products));
\echo 'Products imported successfully!'

-- Import Customers
\echo 'Importing customers...'
COPY customers(customer_id, customer_name, customer_email, customer_phone)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/customers.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('customers_customer_id_seq', (SELECT MAX(customer_id) FROM customers));
\echo 'Customers imported successfully!'

-- Import Sellers (depends on positions)
\echo 'Importing sellers...'
COPY sellers(seller_id, seller_name, position_id)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/sellers.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('sellers_seller_id_seq', (SELECT MAX(seller_id) FROM sellers));
\echo 'Sellers imported successfully!'

-- Import Warehouses
\echo 'Importing warehouses...'
COPY warehouses(warehouse_id, warehouse_name, warehouse_address, warehouse_capacity, warehouse_shelves)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/warehouses.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('warehouses_warehouse_id_seq', (SELECT MAX(warehouse_id) FROM warehouses));
\echo 'Warehouses imported successfully!'

-- ============================================
-- IMPORT TRANSACTION TABLES
-- ============================================

-- Import Orders (depends on customers, sellers, warehouses)
\echo 'Importing orders...'
COPY orders(order_id, order_number, order_date, customer_id, seller_id, warehouse_id)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/orders.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('orders_order_id_seq', (SELECT MAX(order_id) FROM orders));
\echo 'Orders imported successfully!'

-- Import Order Items (depends on orders, products)
\echo 'Importing order items...'
COPY order_items(order_item_id, order_id, product_id, quantity, price)
FROM '/c/Users/Thunder_TUF/Desktop/ДЭ/data/order_items.csv'
DELIMITER ','
CSV HEADER
ENCODING 'UTF8';

SELECT setval('order_items_order_item_id_seq', (SELECT MAX(order_item_id) FROM order_items));
\echo 'Order items imported successfully!'

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

\echo ''
\echo '============================================'
\echo 'Data Import Summary'
\echo '============================================'

SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL
SELECT 'manufacturers', COUNT(*) FROM manufacturers
UNION ALL
SELECT 'positions', COUNT(*) FROM positions
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'warehouses', COUNT(*) FROM warehouses
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
ORDER BY table_name;

\echo ''
\echo 'All data imported successfully!'

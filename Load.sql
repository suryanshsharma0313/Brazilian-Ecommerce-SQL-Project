-- =========================
-- 0. DATABASE SETUP
-- =========================

CREATE DATABASE olist1;CREATE DATABASE olist1;

USE olist1;

SET GLOBAL local_infile = 1;

-- =========================
-- 1. CUSTOMERS
-- =========================

drop table customers;
CREATE TABLE customers (
customer_id VARCHAR(50) PRIMARY KEY,
customer_unique_id VARCHAR(50),
customer_zip_code_prefix VARCHAR(10),
customer_city VARCHAR(100),
customer_state VARCHAR(5)
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- =========================
-- 2. ORDERS
-- =========================
drop table orders;
CREATE TABLE orders (
order_id VARCHAR(50),
customer_id VARCHAR(50),
order_status VARCHAR(50),
order_purchase_timestamp TEXT,
order_approved_at TEXT,
order_delivered_carrier_date TEXT,
order_delivered_customer_date TEXT,
order_estimated_delivery_date TEXT
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

UPDATE orders
SET
order_approved_at = NULLIF(order_approved_at, ''),
order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
order_delivered_customer_date = NULLIF(order_delivered_customer_date, '');

drop  table orders;
ALTER TABLE orders
MODIFY order_id VARCHAR(50) PRIMARY KEY,
MODIFY customer_id VARCHAR(50),
MODIFY order_status VARCHAR(50),
MODIFY order_purchase_timestamp DATETIME,
MODIFY order_approved_at DATETIME,
MODIFY order_delivered_carrier_date DATETIME,
MODIFY order_delivered_customer_date DATETIME,
MODIFY order_estimated_delivery_date DATETIME;

-- =========================
-- 3. PRODUCTS
-- =========================
CREATE TABLE products (
product_id VARCHAR(50),
product_category_name TEXT,
product_name_lenght TEXT,
product_description_lenght TEXT,
product_photos_qty TEXT,
product_weight_g TEXT,
product_length_cm TEXT,
product_height_cm TEXT,
product_width_cm TEXT
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

UPDATE products
SET
product_category_name = NULLIF(product_category_name, ''),
product_name_lenght = NULLIF(product_name_lenght, ''),
product_description_lenght = NULLIF(product_description_lenght, ''),
product_photos_qty = NULLIF(product_photos_qty, ''),
product_weight_g = NULLIF(product_weight_g, ''),
product_length_cm = NULLIF(product_length_cm, ''),
product_height_cm = NULLIF(product_height_cm, ''),
product_width_cm = NULLIF(product_width_cm, '');

ALTER TABLE products
MODIFY product_id VARCHAR(50) PRIMARY KEY,
MODIFY product_category_name VARCHAR(100),
MODIFY product_name_lenght INT,
MODIFY product_description_lenght INT,
MODIFY product_photos_qty INT,
MODIFY product_weight_g INT,
MODIFY product_length_cm INT,
MODIFY product_height_cm INT,
MODIFY product_width_cm INT;

-- =========================
-- 4. ORDER ITEMS
-- =========================
CREATE TABLE order_items (
order_id VARCHAR(50),
order_item_id INT,
product_id VARCHAR(50),
seller_id VARCHAR(50),
shipping_limit_date TEXT,
price DOUBLE,
freight_value DOUBLE
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

ALTER TABLE order_items
MODIFY shipping_limit_date DATETIME;

ALTER TABLE order_items
ADD PRIMARY KEY (order_id, order_item_id);

-- =========================
-- 5. SELLERS
-- =========================
CREATE TABLE sellers (
seller_id VARCHAR(50),
seller_zip_code_prefix VARCHAR(10),
seller_city VARCHAR(100),
seller_state VARCHAR(5)
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_order_items_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

UPDATE sellers
SET seller_state = TRIM(REPLACE(REPLACE(seller_state, '\r', ''), '\n', ''));

DELETE FROM sellers
WHERE LENGTH(seller_state) != 2;

ALTER TABLE sellers
ADD PRIMARY KEY (seller_id);

-- =========================
-- 6. PAYMENTS
-- =========================
CREATE TABLE payments (
order_id VARCHAR(50),
payment_sequential INT,
payment_type VARCHAR(50),
payment_installments INT,
payment_value DOUBLE
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

UPDATE payments
SET order_id = REPLACE(order_id, '"', '');

ALTER TABLE payments
ADD PRIMARY KEY (order_id, payment_sequential);

-- =========================
-- 7. REVIEWS (RAW → CLEAN)
-- =========================
CREATE TABLE reviews_raw (
review_id VARCHAR(50),
order_id VARCHAR(50),
review_score INT,
review_comment_title TEXT,
review_comment_message TEXT,
review_creation_date TEXT,
review_answer_timestamp TEXT
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_order_reviews_dataset.csv'
INTO TABLE reviews_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

CREATE TABLE reviews AS
SELECT
review_id,
order_id,
review_score,
review_comment_title,
review_comment_message,
NULLIF(review_creation_date, '0000-00-00 00:00:00') AS review_creation_date,
NULLIF(review_answer_timestamp, '0000-00-00 00:00:00') AS review_answer_timestamp
FROM reviews_raw;

ALTER TABLE reviews
MODIFY review_creation_date DATETIME,
MODIFY review_answer_timestamp DATETIME;

ALTER TABLE reviews
ADD PRIMARY KEY (review_id, order_id);

-- =========================
-- 8. GEOLOCATION
-- =========================
CREATE TABLE geolocation_raw (
geolocation_zip_code_prefix TEXT,
geolocation_lat TEXT,
geolocation_lng TEXT,
geolocation_city TEXT,
geolocation_state TEXT
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/olist_geolocation_dataset.csv'
INTO TABLE geolocation_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


CREATE TABLE geolocation AS
SELECT
geolocation_zip_code_prefix AS zip_code_prefix,
AVG(CAST(geolocation_lat AS DECIMAL(10,6))) AS lat,
AVG(CAST(geolocation_lng AS DECIMAL(10,6))) AS lng,
MIN(geolocation_city) AS city,
MIN(geolocation_state) AS state
FROM geolocation_raw
GROUP BY geolocation_zip_code_prefix;

ALTER TABLE geolocation
MODIFY zip_code_prefix VARCHAR(10);

ALTER TABLE geolocation
ADD PRIMARY KEY (zip_code_prefix);

-- =========================
-- 9. CATEGORY TRANSLATION
-- =========================
CREATE TABLE category_translation (
product_category_name VARCHAR(100),
product_category_name_english VARCHAR(100)
);

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/Brazilian ECommerce/archive/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

ALTER TABLE category_translation
ADD PRIMARY KEY (product_category_name);

-- =========================
-- 10. FOREIGN KEYS
-- =========================
ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id) REFERENCES products(product_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id) REFERENCES sellers(seller_id);

ALTER TABLE payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id) REFERENCES orders(order_id);

-- =========================
-- 11. FINAL CHECK
-- =========================
SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;

-- =========================
-- 🎉 DONE
-- =========================


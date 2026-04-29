--  DATA CLEANING
-- Check for NULL values for customers table

SELECT
    COALESCE(SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END), 0) AS null_customer_id,
    COALESCE(SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END), 0) AS null_unique_id,
    COALESCE(SUM(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END), 0) AS null_zip,
    COALESCE(SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END), 0) AS null_city,
    COALESCE(SUM(CASE WHEN customer_state IS NULL THEN 1 ELSE 0 END), 0) AS null_state
FROM customers;  
/* INSIGHTS:
No NULL values found in key customer fields and No missing customer identifiers */

--  Check for Duplicates from customers table

SELECT customer_id, COUNT(*) AS cnt
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

--  Discover Repeat Customers 

SELECT 
    COUNT(customer_id) AS total_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(customer_id) - COUNT(DISTINCT customer_unique_id) AS repeat_order_count
FROM customers;
/* INSIGHTS:
Total records (orders/customers entries): 99,441
nique customers: 96,096 */

-- Check for NULL Values for ORDERS table

SELECT 
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)                    AS null_order_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)                 AS null_customer_id,
    SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END)                AS null_status,
    SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END)    AS null_purchase,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END)           AS null_approved,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS null_carrier,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS null_delivered,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END) AS null_estimated
FROM orders;

/* Insights
Some missing values in:
order_approved_at (160)
order_delivered_carrier_date (1,783)
order_delivered_customer_date (2,965)

Missing delivery-related fields likely indicate:
 Orders that are not yet delivered or still in process */
 
 --  Diagnose Why NULLs Exist in orders table
 SELECT 
    order_status,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS null_delivered,
    ROUND(SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) 
        * 100.0 / COUNT(*), 1) AS null_pct
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;
/* Insights
The data shows that NULL values are not errors, but rather a reflection of the order lifecycle. */

 -- Verify Date Range from orders
 
 SELECT 
    MIN(order_purchase_timestamp) AS earliest,
    MAX(order_purchase_timestamp) AS latest,
    TIMESTAMPDIFF(MONTH, MIN(order_purchase_timestamp), 
        MAX(order_purchase_timestamp)) AS months_span
FROM orders;
/* Insights
The dataset spans approximately 25 months, covering the period from September 2016 to October 2018. */

--  Validate Price Ranges for order items

 SELECT 
    COUNT(*) AS total_rows,
    MIN(price) AS min_price, MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price,
    MIN(freight_value) AS min_freight, MAX(freight_value) AS max_freight,
    ROUND(AVG(freight_value), 2) AS avg_freight,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS null_price,
    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS null_freight
FROM order_items;

--  Find Missing Categories from products table

SELECT 
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS null_category,
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END)      AS null_weight
FROM products;
/* Indights 
 There are 610 products missing a product_category_name This is a relatively high number that could impact your ability to run sales reports by category */
 
 -- Fix Missing Categories from ptoducts
 
 --  See what the NULL products look like
SELECT product_id, product_category_name, product_weight_g
FROM products 
WHERE product_category_name IS NULL
LIMIT 5;

 --  Replace NULL with 'unknown'
UPDATE products 
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL;
 --  Verify the fix
 SELECT COUNT(*) AS remaining_nulls 
FROM products 
WHERE product_category_name IS NULL;

--  Identify and Remove Bad Records from payments table

SELECT payment_type, 
    COUNT(*) AS cnt, 
    ROUND(SUM(payment_value), 2) AS total_value,
    ROUND(AVG(payment_value), 2) AS avg_value
FROM payments
GROUP BY payment_type
ORDER BY total_value DESC;
/* Insights
Credit cards are the primary engine for this business, accounting for the highest volume of transactions (76,795) and the highest average order value (163.32). */

 -- Analyze Score Distribution from distribution
 
 SELECT 
    review_score,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM reviews), 1) AS pct
FROM reviews
GROUP BY review_score
ORDER BY review_score;
/*  57.8% five-star but 11.5% one-star. Notice: 2-star (3.2%) is the SMALLEST group. This is a
bimodal distribution — people love it or hate it, few are neutral. This pattern is common in e-commerce and suggests
the experience depends heavily on specific factors (like delivery speed). */

-- Check NULL comments 
SELECT 
    SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END) AS null_title,
    SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END) AS null_message
FROM reviews;

--  Quick Checks from  SELLERS & GEOLOCATION 

-- Sellers: zero NULLs
SELECT SUM(CASE WHEN seller_city IS NULL THEN 1 ELSE 0 END) AS null_city,
       SUM(CASE WHEN seller_state IS NULL THEN 1 ELSE 0 END) AS null_state
FROM sellers;

-- Output: 0, 0-- Geolocation: expected duplicates (multiple lat/lng per zip)
SELECT zip_code_prefix, COUNT(*) AS entries
FROM geolocation
GROUP BY zip_code_prefix
ORDER BY entries DESC LIMIT 3;

/* Insights
 One zip code has 3,899 coordinate entries. This is by design — each entry is a slightly different
lat/lng point within that zip area. For mapping, we'd aggregate: AVG(lat), AVG(lng) per zip */


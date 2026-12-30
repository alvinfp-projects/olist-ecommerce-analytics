-- Create Tables

CREATE TABLE customers (
    customer_id              VARCHAR(50) PRIMARY KEY,
    customer_unique_id       VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city            VARCHAR(100),
    customer_state           CHAR(2)
);

CREATE TABLE orders (
    order_id                      VARCHAR(50) PRIMARY KEY,
    customer_id                   VARCHAR(50),
    order_status                  VARCHAR(30),
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE products (
    product_id                    VARCHAR(50) PRIMARY KEY,
    product_category_name         VARCHAR(100),
    product_name_lenght           NUMERIC,
    product_description_lenght    NUMERIC,
    product_photos_qty            NUMERIC,
    product_weight_g              NUMERIC,
    product_length_cm             NUMERIC,
    product_height_cm             NUMERIC,
    product_width_cm              NUMERIC,
    product_category_name_english VARCHAR(100)
);

CREATE TABLE order_items (
    order_id            VARCHAR(50),
    order_item_id       INT,
    product_id          VARCHAR(50),
    seller_id           VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10, 2),
    freight_value       NUMERIC(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_reviews (
    order_id     VARCHAR(50) PRIMARY KEY,
    review_score NUMERIC(4, 2)
);


-- Rows Check

SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews;


-- Create View

CREATE OR REPLACE VIEW v_olist_analytics AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    CASE
        WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
        THEN 1
        ELSE 0
    END AS is_late,
    oi.order_item_id,
    oi.product_id,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    p.product_category_name_english AS category,
    c.customer_city,
    c.customer_state,
    r.review_score
FROM order_items oi
JOIN orders o             ON oi.order_id = o.order_id
LEFT JOIN products p      ON oi.product_id = p.product_id
LEFT JOIN customers c     ON o.customer_id = c.customer_id
LEFT JOIN order_reviews r ON oi.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

SELECT COUNT(*) AS total_rows FROM v_olist_analytics;
SELECT * FROM v_olist_analytics;


-- Business question 1: How is the monthly revenue trend?

SELECT
    order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_revenue
FROM v_olist_analytics
GROUP BY order_month
ORDER BY order_month;


-- Business question 2: Which category contribute the most to revenue?

SELECT
    category,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(
        100.0 * SUM(price) / SUM(SUM(price)) OVER (),
        2
    ) AS revenue_share_pct
FROM v_olist_analytics
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;


-- Business question 3: Do late orders receive lower reviews?

WITH order_level AS (
    SELECT
        order_id,
        MAX(is_late) AS is_late,
        MAX(review_score) AS review_score
    FROM v_olist_analytics
    WHERE review_score IS NOT NULL
    GROUP BY order_id
)
SELECT
    CASE WHEN is_late = 1 THEN 'Late' ELSE 'On Time' END AS delivery_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM order_level
GROUP BY is_late
ORDER BY is_late;


-- Business question 4: Which state have high revenue but a high late rate?

WITH order_state AS (
    SELECT
        order_id,
        customer_state,
        SUM(price) AS order_revenue,
        MAX(is_late) AS is_late
    FROM v_olist_analytics
    GROUP BY order_id, customer_state
)
SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_revenue), 2) AS total_revenue,
    ROUND(100.0 * AVG(is_late), 2) AS late_rate_pct
FROM order_state
GROUP BY customer_state
ORDER BY total_revenue DESC
LIMIT 10;


-- Download CSV for Dashboarding

SELECT * FROM v_olist_analytics;

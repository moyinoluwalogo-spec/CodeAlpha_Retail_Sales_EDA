SHOW TABLES;

DESCRIBE customers;

DESCRIBE orders;

DESCRIBE order_details;

DESCRIBE products;

DESCRIBE stores;

## Record count ##
SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_products
FROM products;

SELECT COUNT(*) AS total_stores
FROM stores;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT COUNT(*) AS total_order_details
FROM order_details;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM customers;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders
FROM orders;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_detail_id) AS unique_order_details
FROM order_details;

## Checking for missing values ##
SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS missing_customer_id,
    SUM(CASE WHEN first_name IS NULL THEN 1 ELSE 0 END) AS missing_first_name,
    SUM(CASE WHEN last_name IS NULL THEN 1 ELSE 0 END) AS missing_last_name,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS missing_email,
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS missing_city,
    SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS missing_state,
    SUM(CASE WHEN signup_date IS NULL THEN 1 ELSE 0 END) AS missing_signup_date
FROM customers;

SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS missing_customer_id,
    SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS missing_store_id,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_date,
    SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END) AS missing_order_status,
    SUM(CASE WHEN payment_method IS NULL THEN 1 ELSE 0 END) AS missing_payment_method
FROM orders;

SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS missing_order_id,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS missing_product_id,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS missing_quantity,
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS missing_unit_price,
    SUM(CASE WHEN discount_pct IS NULL THEN 1 ELSE 0 END) AS missing_discount
FROM order_details;

SELECT
    SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS missing_product_name,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS missing_category,
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS missing_price
FROM products;

SELECT
    SUM(CASE WHEN store_name IS NULL THEN 1 ELSE 0 END) AS missing_store_name,
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS missing_city,
    SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS missing_state
FROM stores;

## Explore order statuses ##
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

## Explore payment method ##
SELECT
    payment_method,
    COUNT(*) AS total_orders
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;

SELECT
    payment_method,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;

## Explore product category ##
SELECT
    category,
    COUNT(*) AS total_products
FROM products
GROUP BY category
ORDER BY total_products DESC;

## product quatities and prices analysis ##
SELECT
    COUNT(*) AS total_order_details,
    SUM(quantity) AS total_quantity_sold,
    AVG(quantity) AS average_quantity,
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    AVG(unit_price) AS average_unit_price,
    MIN(unit_price) AS minimum_unit_price,
    MAX(unit_price) AS maximum_unit_price
FROM order_details;

## Explore discount ##
SELECT
    MIN(discount_pct) AS minimum_discount,
    MAX(discount_pct) AS maximum_discount,
    AVG(discount_pct) AS average_discount
FROM order_details;

## sales analysis ##
SELECT
    SUM(quantity * unit_price * (1 - discount_pct /100)) AS total_revenue
FROM order_details;

SELECT
    product_id,
    SUM(quantity * unit_price * (1 - discount_pct /100)) AS total_revenue
FROM order_details
GROUP BY product_id
ORDER BY total_revenue DESC;

SELECT
    p.category,
    SUM(od.quantity * od.unit_price * (1 - od.discount_pct /100)) AS total_revenue
FROM order_details od
JOIN products p
    ON od.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

## customer analysis ##
SELECT
    o.customer_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        od.quantity * od.unit_price *
        (1 - od.discount_pct / 100)
    ) AS total_revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.customer_id
ORDER BY total_revenue DESC
LIMIT 10;

## customer purchase frequency ##
SELECT
    order_count,
    COUNT(*) AS number_of_customers
FROM (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM orders
    GROUP BY customer_id
) AS customer_orders
GROUP BY order_count
ORDER BY order_count;

## customer revenue ##
SELECT
    COUNT(*) AS total_customers,
    SUM(total_revenue) AS total_revenue,
    AVG(total_revenue) AS average_revenue_per_customer
FROM (
    SELECT
        o.customer_id,
        SUM(
            od.quantity * od.unit_price *
            (1 - od.discount_pct / 100)
        ) AS total_revenue
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.customer_id
) AS customer_summary;

## store performance analysis ##
SELECT
    s.store_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        od.quantity * od.unit_price *
        (1 - od.discount_pct / 100)
    ) AS total_revenue
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY s.store_name
ORDER BY total_revenue DESC;

## monthly sales trend ##
SELECT
    MONTHNAME(o.order_date) AS sales_month,
    MONTH(o.order_date) AS month_number,
    SUM(
        od.quantity * od.unit_price *
        (1 - od.discount_pct / 100)
    ) AS total_revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY
    MONTH(o.order_date),
    MONTHNAME(o.order_date)
ORDER BY month_number;

## order date ##
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(DISTINCT order_date) AS unique_order_dates
FROM orders;


## order status analysis ##
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

## product peformane analysis ##
SELECT
    p.product_name,
    p.category,
    SUM(od.quantity) AS total_quantity_sold,
    SUM(
        od.quantity * od.unit_price *
        (1 - od.discount_pct / 100)
    ) AS total_revenue
FROM order_details od
JOIN products p
    ON od.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    p.product_name,
    p.category,
    SUM(od.quantity) AS total_quantity_sold
FROM order_details od
JOIN products p
    ON od.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_quantity_sold DESC
LIMIT 10;

## discount analysis ##
SELECT
    discount_pct,
    COUNT(*) AS transaction_count,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM order_details),
        2
    ) AS percentage
FROM order_details
GROUP BY discount_pct
ORDER BY discount_pct;

## revenue by discount
SELECT
    discount_pct,
    COUNT(*) AS transaction_count,
    SUM(
        quantity * unit_price *
        (1 - discount_pct / 100)
    ) AS total_revenue
FROM order_details
GROUP BY discount_pct
ORDER BY discount_pct;

## data anomaly ##
SELECT
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    AVG(quantity) AS average_quantity,
    STDDEV(quantity) AS quantity_std_deviation
FROM order_details;

SELECT
    MIN(unit_price) AS minimum_price,
    MAX(unit_price) AS maximum_price,
    AVG(unit_price) AS average_price,
    STDDEV(unit_price) AS price_std_deviation
FROM order_details;

SELECT
    p.product_name,
    p.category,
    MAX(od.unit_price) AS unit_price
FROM order_details od
JOIN products p
    ON od.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY unit_price DESC
LIMIT 10;

SELECT
    p.product_name,
    p.category,
    MIN(od.unit_price) AS unit_price
FROM order_details od
JOIN products p
    ON od.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY unit_price ASC
LIMIT 10;

## invalid values ##
SELECT *
FROM order_details
WHERE quantity <= 0
   OR unit_price <= 0
   OR discount_pct < 0
   OR discount_pct > 100;
  
  ## order status vs revenue ##
  SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        od.quantity * od.unit_price *
        (1 - od.discount_pct / 100)
    ) AS recorded_revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.order_status
ORDER BY recorded_revenue DESC;
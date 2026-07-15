-- ============================================================
-- Olist Brazilian E-Commerce — SQL Analysis
-- Author: Dilshad Hussain
-- Database: MySQL
-- ============================================================


-- ============================================================
-- SETUP (run once)
-- ============================================================

-- Indexes on JOIN keys — makes multi-table JOINs fast and
-- prevents query timeouts on 100K+ row tables.
CREATE INDEX idx_items_order   ON olist_order_items_dataset(order_id);
CREATE INDEX idx_items_seller  ON olist_order_items_dataset(seller_id);
CREATE INDEX idx_orders_id     ON olist_orders_dataset(order_id);
CREATE INDEX idx_sellers_id    ON olist_sellers_dataset(seller_id);
CREATE INDEX idx_orders_cust   ON olist_orders_dataset(customer_id);
CREATE INDEX idx_customers_id  ON olist_customers_dataset(customer_id);


-- ============================================================
-- QUERY 1 — Top sellers by revenue + delivery performance
-- Business question: Which sellers bring the most revenue,
-- and do they deliver on time?
-- ============================================================
SELECT
    s.seller_state,
    s.seller_id,
    SUM(i.price)                                   AS total_revenue,
    COUNT(*)                                       AS total_orders,
    AVG(CASE WHEN o.order_delivered_customer_date
                  > o.order_estimated_delivery_date
             THEN 1 ELSE 0 END) * 100              AS late_delivery_pct
FROM olist_order_items_dataset i
JOIN olist_sellers_dataset s ON i.seller_id = s.seller_id
JOIN olist_orders_dataset  o ON o.order_id  = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_state, s.seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- ============================================================
-- QUERY 2 — Monthly repeat customer rate
-- Business question: What % of each month's orders come from
-- repeat customers?
--
-- Data trap: customer_id is regenerated per order. The true
-- customer identity is customer_unique_id. Using customer_id
-- would make every customer look "new" (0% repeat rate).
-- ============================================================
WITH first_orders AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')  AS order_month,
    AVG(CASE WHEN o.order_purchase_timestamp > f.first_order
             THEN 1 ELSE 0 END) * 100                 AS repeat_rate_pct
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
JOIN first_orders f            ON c.customer_unique_id = f.customer_unique_id
GROUP BY order_month
ORDER BY order_month;


-- ============================================================
-- QUERY 3 — Top 3 sellers per product category
-- Business question: Who are the top 3 revenue sellers in
-- each category? (Reveals concentration risk.)
--
-- Note: RANK() cannot be filtered directly in WHERE, so it is
-- computed inside a CTE and filtered in the outer query.
-- ============================================================
WITH ranking AS (
    SELECT
        p.product_category_name,
        oi.seller_id,
        SUM(oi.price) AS revenue,
        RANK() OVER (
            PARTITION BY p.product_category_name
            ORDER BY SUM(oi.price) DESC
        ) AS rnk
    FROM olist_order_items_dataset oi
    JOIN olist_products_dataset p ON oi.product_id = p.product_id
    GROUP BY p.product_category_name, oi.seller_id
)
SELECT
    product_category_name,
    seller_id,
    revenue,
    rnk
FROM ranking
WHERE rnk <= 3
ORDER BY product_category_name, rnk;

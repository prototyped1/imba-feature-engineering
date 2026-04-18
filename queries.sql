-- =============================================================
-- IMBA ETL SQL Queries
-- =============================================================


-- -------------------------------------------------------------
-- 1. order_products_prior
--    Join orders + order_products, filter to eval_set = 'prior'
-- -------------------------------------------------------------
SELECT a.*,
       b.product_id,
       b.add_to_cart_order,
       b.reordered
FROM orders a
JOIN order_products b
  ON a.order_id = b.order_id
WHERE a.eval_set = 'prior';


-- -------------------------------------------------------------
-- 2. user_features_1
--    Per user: max order number, total days, avg days between orders
-- -------------------------------------------------------------
SELECT user_id,
       MAX(order_number)              AS user_orders,
       SUM(days_since_prior_order)    AS user_period,
       AVG(days_since_prior_order)    AS user_mean_days_since_prior
FROM orders
GROUP BY user_id;


-- -------------------------------------------------------------
-- 3. user_features_2
--    Per user (from order_products_prior):
--      total products, distinct products, reorder ratio
-- -------------------------------------------------------------
SELECT user_id,
       COUNT(product_id)                                                       AS user_total_products,
       COUNT(DISTINCT product_id)                                               AS user_distinct_products,
       SUM(reordered) / SUM(CASE WHEN order_number > 1 THEN 1 ELSE 0 END)     AS user_reorder_ratio
FROM order_products_prior
GROUP BY user_id;


-- -------------------------------------------------------------
-- 4. up_features
--    Per user-product pair (from order_products_prior):
--      order count, first/last order number, avg cart position
-- -------------------------------------------------------------
SELECT user_id,
       product_id,
       COUNT(order_id)             AS up_orders,
       MIN(order_number)           AS up_first_order,
       MAX(order_number)           AS up_last_order,
       AVG(add_to_cart_order)      AS up_avg_cart_position
FROM order_products_prior
GROUP BY user_id, product_id;


-- -------------------------------------------------------------
-- 5. prd_features
--    Per product (from order_products_prior):
--      total orders, reorders, first-time purchases, second-time purchases
--
--    product_seq_time: sequential purchase rank per user-product pair
--      (1 = first time user bought this product, 2 = second time, etc.)
-- -------------------------------------------------------------
SELECT product_id,
       COUNT(order_id)                                         AS prd_count,
       SUM(reordered)                                          AS prd_reorders,
       SUM(CASE WHEN product_seq_time = 1 THEN 1 ELSE 0 END)  AS prd_first_orders,
       SUM(CASE WHEN product_seq_time = 2 THEN 1 ELSE 0 END)  AS prd_second_orders
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY user_id, product_id
               ORDER BY order_number
           ) AS product_seq_time
    FROM order_products_prior
) t
GROUP BY product_id;

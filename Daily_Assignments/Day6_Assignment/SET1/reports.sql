-- =====================================================================
-- reports.sql  -  Retail Sales Reporting   (MySQL 8.0 / MariaDB 10.5+)
-- Run setup.sql first (creates database `retail` with sample data).
-- Conventions
--   * "valid order"  = orders.status <> 'Cancelled'
--   * line revenue   = quantity * unit_price * (1 - COALESCE(discount_pct,0)/100)
--   * report date    = 2026-12-20 (fixed so the DATEDIFF results are repeatable;
--                      use CURDATE() in production)
-- =====================================================================
USE retail;
SET @report_date = '2026-12-20';

-- ---------------------------------------------------------------------
-- Q1. Top-5 products by revenue
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       p.category,
       SUM(oi.quantity)                                                        AS units_sold,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)),2) AS revenue
FROM   order_items oi
JOIN   orders   o ON o.order_id   = oi.order_id
JOIN   products p ON p.product_id = oi.product_id
WHERE  o.status <> 'Cancelled'
GROUP  BY p.product_id, p.product_name, p.category
ORDER  BY revenue DESC
LIMIT  5;

-- ---------------------------------------------------------------------
-- Q2. Month-wise sales
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(o.order_date,'%Y-%m')                                       AS sales_month,
       COUNT(DISTINCT o.order_id)                                              AS orders,
       SUM(oi.quantity)                                                        AS units_sold,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)),2) AS revenue
FROM   orders o
JOIN   order_items oi ON oi.order_id = o.order_id
WHERE  o.status <> 'Cancelled'
GROUP  BY DATE_FORMAT(o.order_date,'%Y-%m')
ORDER  BY sales_month;

-- ---------------------------------------------------------------------
-- Q3. Customers with more than three orders (HAVING)
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer,
       c.city,
       COUNT(o.order_id)                    AS order_count
FROM   customers c
JOIN   orders o ON o.customer_id = c.customer_id
WHERE  o.status <> 'Cancelled'
GROUP  BY c.customer_id, c.first_name, c.last_name, c.city
HAVING COUNT(o.order_id) > 3
ORDER  BY order_count DESC, c.customer_id;

-- ---------------------------------------------------------------------
-- Q4. Average basket value per city
--     (basket = total of one order, so totals are computed per order first)
-- ---------------------------------------------------------------------
WITH order_totals AS (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)) AS basket_value
    FROM   orders o
    JOIN   order_items oi ON oi.order_id = o.order_id
    WHERE  o.status <> 'Cancelled'
    GROUP  BY o.order_id, o.customer_id
)
SELECT c.city,
       COUNT(*)                         AS orders,
       ROUND(AVG(t.basket_value),2)     AS avg_basket_value
FROM   order_totals t
JOIN   customers c ON c.customer_id = t.customer_id
GROUP  BY c.city
ORDER  BY avg_basket_value DESC;

-- ---------------------------------------------------------------------
-- Q5. Orders without payment (LEFT JOIN ... IS NULL)
-- ---------------------------------------------------------------------
SELECT o.order_id,
       o.order_date,
       o.status,
       CONCAT(c.first_name,' ',c.last_name) AS customer
FROM   orders o
LEFT   JOIN payments p ON p.order_id = o.order_id
JOIN   customers c     ON c.customer_id = o.customer_id
WHERE  p.payment_id IS NULL
ORDER  BY o.order_id;

-- ---------------------------------------------------------------------
-- Q6. Customers with no orders
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer,
       c.city,
       c.signup_date
FROM   customers c
LEFT   JOIN orders o ON o.customer_id = c.customer_id
WHERE  o.order_id IS NULL
ORDER  BY c.customer_id;

-- ---------------------------------------------------------------------
-- Q7. Product-category revenue share (window function for the grand total)
-- ---------------------------------------------------------------------
SELECT p.category,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)),2) AS revenue,
       ROUND(100 * SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100))
                 / SUM(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100))) OVER (),2) AS revenue_share_pct
FROM   order_items oi
JOIN   orders   o ON o.order_id   = oi.order_id
JOIN   products p ON p.product_id = oi.product_id
WHERE  o.status <> 'Cancelled'
GROUP  BY p.category
ORDER  BY revenue DESC;

-- ---------------------------------------------------------------------
-- Q8. Day with the highest sales (tie-safe: returns every day equal to the max)
-- ---------------------------------------------------------------------
WITH daily AS (
    SELECT o.order_date,
           COUNT(DISTINCT o.order_id) AS orders,
           ROUND(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)),2) AS revenue
    FROM   orders o
    JOIN   order_items oi ON oi.order_id = o.order_id
    WHERE  o.status <> 'Cancelled'
    GROUP  BY o.order_date
)
SELECT order_date, DAYNAME(order_date) AS weekday, orders, revenue
FROM   daily
WHERE  revenue = (SELECT MAX(revenue) FROM daily);

-- ---------------------------------------------------------------------
-- Q9. Customer-friendly output column (UPPER, CONCAT, DATEDIFF, FORMAT, ROUND)
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       CONCAT(UPPER(c.last_name), ', ', c.first_name,
              ' (', c.city, ') | ',
              COUNT(o.order_id), IF(COUNT(o.order_id)=1,' order',' orders'), ' | Rs. ', FORMAT(COALESCE(SUM(t.total),0),2),
              ' spent | avg Rs. ', FORMAT(ROUND(COALESCE(AVG(t.total),0),0),0),
              ' per order | customer for ', DATEDIFF(@report_date, c.signup_date), ' days',
              IF(MAX(o.order_date) IS NULL, ' | never ordered',
                 CONCAT(' | last order ', DATEDIFF(@report_date, MAX(o.order_date)),
                        IF(DATEDIFF(@report_date, MAX(o.order_date))=1,' day ago',' days ago')))
       ) AS customer_summary
FROM   customers c
LEFT   JOIN orders o ON o.customer_id = c.customer_id AND o.status <> 'Cancelled'
LEFT   JOIN (SELECT order_id,
                    SUM(quantity*unit_price*(1-COALESCE(discount_pct,0)/100)) AS total
             FROM order_items GROUP BY order_id) t ON t.order_id = o.order_id
GROUP  BY c.customer_id, c.first_name, c.last_name, c.city, c.signup_date
ORDER  BY c.customer_id;

-- ---------------------------------------------------------------------
-- Q10. NULL behaviour: COUNT(*), COUNT(column), AVG
-- ---------------------------------------------------------------------
-- (a) customers.phone has 3 NULLs out of 8 rows
SELECT COUNT(*)      AS count_star,        -- counts rows
       COUNT(phone)  AS count_phone,       -- counts non-NULL values only
       COUNT(*) - COUNT(phone) AS null_phones
FROM   customers;

-- (b) order_items.discount_pct: NULL means "no discount recorded"
SELECT COUNT(*)                       AS line_items,
       COUNT(discount_pct)            AS lines_with_discount,
       ROUND(AVG(discount_pct),2)     AS avg_ignoring_nulls,        -- SUM / COUNT(discount_pct)
       ROUND(AVG(COALESCE(discount_pct,0)),2) AS avg_nulls_as_zero  -- SUM / COUNT(*)
FROM   order_items;

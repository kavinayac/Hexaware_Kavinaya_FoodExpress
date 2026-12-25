-- Set 3: reports (run reservation.sql first)
USE RetailStockDB;
GO

-- Task 2: products with stock below the category average (correlated subquery)
SELECT p.category, p.product_name, p.stock
FROM dbo.Product p
WHERE p.stock < (SELECT AVG(1.0 * x.stock) FROM dbo.Product x WHERE x.category = p.category)
ORDER BY p.category, p.stock;

-- Task 3: top three products by sales in each category (Sep to Nov 2026)
WITH ProductSales AS (
    SELECT p.category, p.product_name, SUM(ol.quantity * ol.unit_price) AS sales
    FROM dbo.Product p
    JOIN dbo.OrderLine ol ON ol.product_id = p.product_id
    JOIN dbo.Orders o ON o.order_id = ol.order_id
    WHERE o.status = 'Paid' AND o.order_date >= '2026-09-01' AND o.order_date < '2026-12-01'
    GROUP BY p.category, p.product_name
),
Ranked AS (
    SELECT category, product_name, sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC, product_name) AS rn
    FROM ProductSales
)
SELECT category, rn, product_name, sales
FROM Ranked
WHERE rn <= 3
ORDER BY category, rn;

-- Task 4: month-on-month change for each product
WITH Monthly AS (
    SELECT p.product_name,
           DATEFROMPARTS(YEAR(o.order_date), MONTH(o.order_date), 1) AS sales_month,
           SUM(ol.quantity * ol.unit_price) AS sales
    FROM dbo.Product p
    JOIN dbo.OrderLine ol ON ol.product_id = p.product_id
    JOIN dbo.Orders o ON o.order_id = ol.order_id
    WHERE o.status = 'Paid' AND o.order_date >= '2026-09-01' AND o.order_date < '2026-12-01'
    GROUP BY p.product_name, DATEFROMPARTS(YEAR(o.order_date), MONTH(o.order_date), 1)
)
SELECT product_name, sales_month, sales,
       LAG(sales)  OVER (PARTITION BY product_name ORDER BY sales_month) AS previous_month,
       sales - LAG(sales) OVER (PARTITION BY product_name ORDER BY sales_month) AS sales_change,
       LEAD(sales) OVER (PARTITION BY product_name ORDER BY sales_month) AS next_month
FROM Monthly
ORDER BY product_name, sales_month;
GO

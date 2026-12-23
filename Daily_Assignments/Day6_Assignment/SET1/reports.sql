USE master;
GO

IF DB_ID('retail') IS NOT NULL
BEGIN
    ALTER DATABASE retail SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;
    DROP DATABASE retail;
END;
GO

CREATE DATABASE retail;
GO

USE retail;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name VARCHAR(40) NOT NULL,
    email VARCHAR(80) NOT NULL,
    phone VARCHAR(15) NULL,
    city VARCHAR(40) NOT NULL,
    signup_date DATE NOT NULL
);
GO

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    category VARCHAR(30) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);
GO

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(12) NOT NULL,
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);
GO

CREATE TABLE order_items (
    order_item_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_pct DECIMAL(5,2) NULL,
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);
GO

CREATE TABLE payments (
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    method VARCHAR(10) NOT NULL,
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);
GO

INSERT INTO customers VALUES
(1,'Asha','Raman','asha@example.com','9840011111','Coimbatore','2025-01-15'),
(2,'Bala','Kumar','bala@example.com','9840022222','Chennai','2025-03-02'),
(3,'Chitra','Devi','chitra@example.com',NULL,'Coimbatore','2025-06-20'),
(4,'Dinesh','Babu','dinesh@example.com','9840044444','Madurai','2025-09-11'),
(5,'Esha','Iyer','esha@example.com',NULL,'Chennai','2026-02-08'),
(6,'Farhan','Ali','farhan@example.com','9840066666','Bengaluru','2026-05-30'),
(7,'Gita','Nair','gita@example.com','9840077777','Coimbatore','2026-08-14'),
(8,'Hari','Prasad','hari@example.com',NULL,'Madurai','2026-11-01');
GO

INSERT INTO products VALUES
(1,'Wireless Mouse','Electronics',799.00),
(2,'Mechanical Keyboard','Electronics',3499.00),
(3,'USB-C Hub','Electronics',1999.00),
(4,'Cotton T-Shirt','Apparel',599.00),
(5,'Running Shoes','Apparel',2999.00),
(6,'Steel Water Bottle','Home',499.00),
(7,'Desk Lamp','Home',1299.00),
(8,'Notebook Pack','Stationery',249.00);
GO

INSERT INTO orders VALUES
(101,1,'2026-10-05','Delivered'),
(102,2,'2026-10-12','Delivered'),
(103,1,'2026-10-20','Delivered'),
(104,3,'2026-10-28','Delivered'),
(105,1,'2026-11-03','Delivered'),
(106,4,'2026-11-10','Delivered'),
(107,2,'2026-11-10','Delivered'),
(108,5,'2026-11-18','Delivered'),
(109,1,'2026-11-25','Delivered'),
(110,3,'2026-12-01','Delivered'),
(111,2,'2026-12-05','Delivered'),
(112,2,'2026-12-12','Delivered'),
(113,5,'2026-12-12','Delivered'),
(114,6,'2026-12-15','Pending'),
(115,4,'2026-12-18','Cancelled'),
(116,3,'2026-12-19','Delivered');
GO

INSERT INTO order_items
(order_id,product_id,quantity,unit_price,discount_pct)
VALUES
(101,1,2,799,NULL),
(101,6,1,499,NULL),
(102,2,1,3499,10),
(103,5,1,2999,NULL),
(103,4,2,599,NULL),
(104,3,1,1999,NULL),
(105,2,1,3499,NULL),
(105,1,1,799,5),
(106,7,2,1299,NULL),
(107,4,3,599,NULL),
(108,5,2,2999,10),
(109,3,2,1999,NULL),
(109,6,2,499,NULL),
(110,1,3,799,NULL),
(111,5,1,2999,NULL),
(111,7,1,1299,NULL),
(112,2,1,3499,NULL),
(113,4,1,599,NULL),
(113,6,4,499,NULL),
(114,3,1,1999,NULL),
(115,2,2,3499,NULL),
(116,7,1,1299,NULL),
(116,4,2,599,NULL);
GO

INSERT INTO payments
(order_id, amount, payment_date, method)
SELECT
    o.order_id,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct,0) / 100.0)
        ), 2
    ),
    DATEADD(DAY, o.order_id % 3, o.order_date),
    CASE (o.order_id % 3)
        WHEN 0 THEN 'UPI'
        WHEN 1 THEN 'Card'
        WHEN 2 THEN 'COD'
    END
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY o.order_id, o.order_date;
GO

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;
GO

USE retail;
GO

DECLARE @report_date DATE = '2026-12-20';

SELECT TOP 5
       p.product_id,
       p.product_name,
       p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - COALESCE(oi.discount_pct,0) / 100.0)),2) AS revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC;
GO

DECLARE @report_date DATE = '2026-12-20';

SELECT FORMAT(o.order_date,'yyyy-MM') AS sales_month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - COALESCE(oi.discount_pct,0) / 100.0)),2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'Cancelled'
GROUP BY FORMAT(o.order_date,'yyyy-MM')
ORDER BY sales_month;
GO

SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer,
       c.city,
       COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
HAVING COUNT(o.order_id) > 3
ORDER BY order_count DESC, c.customer_id;
GO

WITH order_totals AS (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity * oi.unit_price *
           (1 - COALESCE(oi.discount_pct,0) / 100.0)) AS basket_value
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id, o.customer_id
)
SELECT c.city,
       COUNT(*) AS orders,
       ROUND(AVG(t.basket_value),2) AS avg_basket_value
FROM order_totals t
JOIN customers c ON c.customer_id = t.customer_id
GROUP BY c.city
ORDER BY avg_basket_value DESC;
GO

SELECT o.order_id,
       o.order_date,
       o.status,
       CONCAT(c.first_name,' ',c.last_name) AS customer
FROM orders o
LEFT JOIN payments p ON p.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE p.payment_id IS NULL
ORDER BY o.order_id;
GO

SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer,
       c.city,
       c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
GO

SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price *
       (1 - COALESCE(oi.discount_pct,0) / 100.0)),2) AS revenue,
       ROUND(
           100.0 * SUM(oi.quantity * oi.unit_price *
           (1 - COALESCE(oi.discount_pct,0) / 100.0))
           / SUM(SUM(oi.quantity * oi.unit_price *
           (1 - COALESCE(oi.discount_pct,0) / 100.0))) OVER (),
           2
       ) AS revenue_share_pct
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;
GO

WITH daily AS (
    SELECT o.order_date,
           COUNT(DISTINCT o.order_id) AS orders,
           ROUND(SUM(oi.quantity * oi.unit_price *
           (1 - COALESCE(oi.discount_pct,0) / 100.0)),2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_date
)
SELECT order_date,
       DATENAME(WEEKDAY,order_date) AS weekday,
       orders,
       revenue
FROM daily
WHERE revenue = (SELECT MAX(revenue) FROM daily);
GO

DECLARE @report_date DATE = '2026-12-20';

SELECT c.customer_id,
       CONCAT(
           UPPER(c.last_name), ', ', c.first_name,
           ' (', c.city, ') | ',
           COUNT(o.order_id),
           CASE WHEN COUNT(o.order_id) = 1
                THEN ' order' ELSE ' orders' END,
           ' | Rs. ',
           FORMAT(COALESCE(SUM(t.total),0),'N2'),
           ' spent | avg Rs. ',
           FORMAT(ROUND(COALESCE(AVG(t.total),0),0),'N0'),
           ' per order | customer for ',
           DATEDIFF(DAY,c.signup_date,@report_date),
           ' days',
           CASE
               WHEN MAX(o.order_date) IS NULL
                   THEN ' | never ordered'
               ELSE CONCAT(
                   ' | last order ',
                   DATEDIFF(DAY,MAX(o.order_date),@report_date),
                   CASE
                       WHEN DATEDIFF(DAY,MAX(o.order_date),@report_date) = 1
                           THEN ' day ago'
                       ELSE ' days ago'
                   END
               )
           END
       ) AS customer_summary
FROM customers c
LEFT JOIN orders o
    ON o.customer_id = c.customer_id
    AND o.status <> 'Cancelled'
LEFT JOIN (
    SELECT order_id,
           SUM(quantity * unit_price *
           (1 - COALESCE(discount_pct,0) / 100.0)) AS total
    FROM order_items
    GROUP BY order_id
) t ON t.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name,
         c.city, c.signup_date
ORDER BY c.customer_id;
GO

SELECT COUNT(*) AS count_star,
       COUNT(phone) AS count_phone,
       COUNT(*) - COUNT(phone) AS null_phones
FROM customers;
GO

SELECT COUNT(*) AS line_items,
       COUNT(discount_pct) AS lines_with_discount,
       ROUND(AVG(discount_pct),2) AS avg_ignoring_nulls,
       ROUND(AVG(COALESCE(discount_pct,0)),2) AS avg_nulls_as_zero
FROM order_items;
GO

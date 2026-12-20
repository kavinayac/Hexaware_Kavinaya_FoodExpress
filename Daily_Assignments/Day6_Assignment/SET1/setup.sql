-- setup.sql : schema + sample data used for the expected results (MySQL 8 / MariaDB 10.5+)
DROP DATABASE IF EXISTS retail;
CREATE DATABASE retail CHARACTER SET utf8mb4;
USE retail;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  first_name  VARCHAR(40) NOT NULL,
  last_name   VARCHAR(40) NOT NULL,
  email       VARCHAR(80) NOT NULL,
  phone       VARCHAR(15) NULL,            -- nullable on purpose (NULL demo)
  city        VARCHAR(40) NOT NULL,
  signup_date DATE NOT NULL
);
CREATE TABLE products (
  product_id   INT PRIMARY KEY,
  product_name VARCHAR(60) NOT NULL,
  category     VARCHAR(30) NOT NULL,
  unit_price   DECIMAL(10,2) NOT NULL
);
CREATE TABLE orders (
  order_id    INT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date  DATE NOT NULL,
  status      VARCHAR(12) NOT NULL,        -- Delivered / Pending / Cancelled
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id      INT NOT NULL,
  product_id    INT NOT NULL,
  quantity      INT NOT NULL,
  unit_price    DECIMAL(10,2) NOT NULL,    -- price at time of sale
  discount_pct  DECIMAL(5,2) NULL,         -- NULL = no discount recorded
  FOREIGN KEY (order_id)   REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE payments (
  payment_id   INT AUTO_INCREMENT PRIMARY KEY,
  order_id     INT NOT NULL,
  amount       DECIMAL(10,2) NOT NULL,
  payment_date DATE NOT NULL,
  method       VARCHAR(10) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers VALUES
 (1,'Asha','Raman','asha@example.com','9840011111','Coimbatore','2025-01-15'),
 (2,'Bala','Kumar','bala@example.com','9840022222','Chennai','2025-03-02'),
 (3,'Chitra','Devi','chitra@example.com',NULL,'Coimbatore','2025-06-20'),
 (4,'Dinesh','Babu','dinesh@example.com','9840044444','Madurai','2025-09-11'),
 (5,'Esha','Iyer','esha@example.com',NULL,'Chennai','2026-02-08'),
 (6,'Farhan','Ali','farhan@example.com','9840066666','Bengaluru','2026-05-30'),
 (7,'Gita','Nair','gita@example.com','9840077777','Coimbatore','2026-08-14'),
 (8,'Hari','Prasad','hari@example.com',NULL,'Madurai','2026-11-01');

INSERT INTO products VALUES
 (1,'Wireless Mouse','Electronics',799.00),
 (2,'Mechanical Keyboard','Electronics',3499.00),
 (3,'USB-C Hub','Electronics',1999.00),
 (4,'Cotton T-Shirt','Apparel',599.00),
 (5,'Running Shoes','Apparel',2999.00),
 (6,'Steel Water Bottle','Home',499.00),
 (7,'Desk Lamp','Home',1299.00),
 (8,'Notebook Pack','Stationery',249.00);

INSERT INTO orders VALUES
 (101,1,'2026-10-05','Delivered'),(102,2,'2026-10-12','Delivered'),
 (103,1,'2026-10-20','Delivered'),(104,3,'2026-10-28','Delivered'),
 (105,1,'2026-11-03','Delivered'),(106,4,'2026-11-10','Delivered'),
 (107,2,'2026-11-10','Delivered'),(108,5,'2026-11-18','Delivered'),
 (109,1,'2026-11-25','Delivered'),(110,3,'2026-12-01','Delivered'),
 (111,2,'2026-12-05','Delivered'),(112,2,'2026-12-12','Delivered'),
 (113,5,'2026-12-12','Delivered'),(114,6,'2026-12-15','Pending'),
 (115,4,'2026-12-18','Cancelled'),(116,3,'2026-12-19','Delivered');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,discount_pct) VALUES
 (101,1,2,799,NULL),(101,6,1,499,NULL),
 (102,2,1,3499,10),
 (103,5,1,2999,NULL),(103,4,2,599,NULL),
 (104,3,1,1999,NULL),
 (105,2,1,3499,NULL),(105,1,1,799,5),
 (106,7,2,1299,NULL),
 (107,4,3,599,NULL),
 (108,5,2,2999,10),
 (109,3,2,1999,NULL),(109,6,2,499,NULL),
 (110,1,3,799,NULL),
 (111,5,1,2999,NULL),(111,7,1,1299,NULL),
 (112,2,1,3499,NULL),
 (113,4,1,599,NULL),(113,6,4,499,NULL),
 (114,3,1,1999,NULL),
 (115,2,2,3499,NULL),
 (116,7,1,1299,NULL),(116,4,2,599,NULL);

-- one payment per delivered order, amount = discounted order total
INSERT INTO payments (order_id, amount, payment_date, method)
SELECT o.order_id,
       ROUND(SUM(oi.quantity*oi.unit_price*(1-COALESCE(oi.discount_pct,0)/100)),2),
       DATE_ADD(o.order_date, INTERVAL (o.order_id MOD 3) DAY),
       ELT(1 + (o.order_id MOD 3), 'UPI','Card','COD')
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY o.order_id, o.order_date;

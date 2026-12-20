DROP DATABASE IF EXISTS RetailReturns;
CREATE DATABASE RetailReturns;
USE RetailReturns;

CREATE TABLE Regions (
  region_id INT PRIMARY KEY,
  region_name VARCHAR(50) NOT NULL
);

CREATE TABLE Stores (
  store_id INT PRIMARY KEY,
  store_name VARCHAR(50) NOT NULL,
  region_id INT NOT NULL,
  FOREIGN KEY (region_id) REFERENCES Regions(region_id)
);

CREATE TABLE Employees (
  employee_id INT PRIMARY KEY,
  employee_name VARCHAR(50) NOT NULL,
  manager_id INT NULL,
  store_id INT NOT NULL,
  FOREIGN KEY (manager_id) REFERENCES Employees(employee_id),
  FOREIGN KEY (store_id) REFERENCES Stores(store_id)
);

CREATE TABLE Customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(50) NOT NULL,
  category VARCHAR(30) NOT NULL
);

CREATE TABLE Orders (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  store_id INT NOT NULL,
  order_date DATE NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
  FOREIGN KEY (store_id) REFERENCES Stores(store_id)
);

CREATE TABLE OrderItems (
  order_item_id INT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES Orders(order_id),
  FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE Returns (
  return_id INT PRIMARY KEY,
  order_item_id INT NOT NULL,
  return_date DATE NOT NULL,
  quantity_returned INT NOT NULL,
  reason VARCHAR(30) NOT NULL,
  processed_by INT NULL,
  FOREIGN KEY (order_item_id) REFERENCES OrderItems(order_item_id),
  FOREIGN KEY (processed_by) REFERENCES Employees(employee_id)
);

CREATE TABLE Refunds (
  refund_id INT PRIMARY KEY,
  return_id INT NOT NULL,
  refund_amount DECIMAL(10,2) NOT NULL,
  refund_date DATE NOT NULL,
  method VARCHAR(20) NOT NULL,
  FOREIGN KEY (return_id) REFERENCES Returns(return_id)
);

INSERT INTO Regions VALUES (1,'North'),(2,'South'),(3,'West');

INSERT INTO Stores VALUES
 (1,'Downtown',1),(2,'Uptown',1),(3,'Harbor',2),
 (4,'Mall',2),(5,'Airport',2),(6,'Outlet',3);

INSERT INTO Employees VALUES
 (1,'Asha',NULL,1),(2,'Ben',1,1),(3,'Chen',1,2),(4,'Dara',NULL,3),(5,'Eli',4,3),
 (6,'Fay',4,4),(7,'Gus',4,5),(8,'Hana',NULL,6),(9,'Ivan',8,6);

INSERT INTO Customers VALUES
 (1,'Priya'),(2,'Marcus'),(3,'Lena'),(4,'Omar'),
 (5,'Sofia'),(6,'Daniel'),(7,'Mei'),(8,'Tariq');

INSERT INTO Products VALUES
 (1,'Headphones','Electronics'),(2,'Phone Case','Electronics'),
 (3,'Jacket','Apparel'),(4,'Sneakers','Apparel'),(5,'Lamp','Home'),(6,'Mug','Home');

INSERT INTO Orders VALUES
 (1,1,1,'2026-10-01'),(2,2,1,'2026-10-03'),(3,3,2,'2026-10-05'),(4,4,3,'2026-10-07'),
 (5,5,3,'2026-10-09'),(6,6,4,'2026-10-11'),(7,7,5,'2026-10-13'),(8,8,6,'2026-10-15'),
 (9,1,4,'2026-10-17'),(10,2,2,'2026-10-19');

INSERT INTO OrderItems VALUES
 (1,1,1,4,100),(2,1,2,2,20),(3,2,3,3,80),(4,2,4,2,60),(5,3,1,3,100),(6,3,5,2,40),
 (7,4,4,5,60),(8,4,6,10,8),(9,5,3,2,80),(10,6,1,3,100),(11,6,4,3,60),(12,7,2,8,20),
 (13,8,5,4,40),(14,8,3,1,80),(15,9,6,6,8),(16,10,1,2,100);

INSERT INTO Returns VALUES
 (1,1,'2026-11-02',1,'Defective',2),
 (2,3,'2026-11-03',1,'Wrong size',2),
 (3,4,'2026-11-04',1,'Changed mind',3),
 (4,5,'2026-11-05',1,'Defective',3),
 (5,7,'2026-11-06',2,'Wrong size',5),
 (6,10,'2026-11-07',1,'Defective',NULL),
 (7,11,'2026-11-08',1,'Wrong size',6),
 (8,13,'2026-11-09',1,'Changed mind',8),
 (9,14,'2026-11-10',1,'Wrong size',8),
 (10,16,'2026-11-11',1,'Defective',NULL),
 (11,9,'2026-11-12',1,'Wrong size',5),
 (12,12,'2026-11-13',1,'Defective',6);

INSERT INTO Refunds VALUES
 (1,1,100,'2026-11-03','card'),(2,2,80,'2026-11-04','card'),(3,3,60,'2026-11-05','store_credit'),
 (4,4,100,'2026-11-06','card'),(5,5,120,'2026-11-07','card'),(6,6,100,'2026-11-08','cash'),
 (7,7,60,'2026-11-09','card'),(8,9,80,'2026-11-11','store_credit'),(9,10,100,'2026-11-12','card'),
 (10,12,20,'2026-11-14','cash');

CREATE VIEW vw_StoreRefunds AS
SELECT s.store_id, s.store_name, s.region_id,
       SUM(rf.refund_amount) AS total_refund
FROM Stores s
JOIN Orders o      ON o.store_id      = s.store_id
JOIN OrderItems oi ON oi.order_id     = o.order_id
JOIN Returns r     ON r.order_item_id = oi.order_item_id
JOIN Refunds rf    ON rf.return_id    = r.return_id
GROUP BY s.store_id, s.store_name, s.region_id;

SELECT p.product_id, p.product_name,
       SUM(oi.quantity) AS units_sold,
       COALESCE(SUM(rt.units_returned), 0) AS units_returned,
       CAST(100.0 * COALESCE(SUM(rt.units_returned), 0) / SUM(oi.quantity) AS DECIMAL(5,1)) AS return_rate_pct
FROM Products p
JOIN OrderItems oi ON oi.product_id = p.product_id
LEFT JOIN (SELECT order_item_id, SUM(quantity_returned) AS units_returned
           FROM Returns GROUP BY order_item_id) rt
       ON rt.order_item_id = oi.order_item_id
GROUP BY p.product_id, p.product_name
HAVING 100.0 * COALESCE(SUM(rt.units_returned), 0) / SUM(oi.quantity) > 10
ORDER BY return_rate_pct DESC;

SELECT c.customer_id, c.customer_name
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Orders o
              JOIN OrderItems oi ON oi.order_id = o.order_id
              JOIN Returns r     ON r.order_item_id = oi.order_item_id
              WHERE o.customer_id = c.customer_id)
  AND NOT EXISTS (SELECT 1 FROM Orders o
                  JOIN OrderItems oi ON oi.order_id = o.order_id
                  JOIN Returns r     ON r.order_item_id = oi.order_item_id
                  JOIN Refunds rf    ON rf.return_id = r.return_id
                  WHERE o.customer_id = c.customer_id);

SELECT store_id, store_name, total_refund
FROM (SELECT store_id, store_name, total_refund,
             RANK() OVER (ORDER BY total_refund DESC) AS rnk
      FROM vw_StoreRefunds) x
WHERE rnk = 1;

SELECT e.employee_id, e.employee_name, m.employee_name AS manager_name
FROM Employees e
LEFT JOIN Employees m ON m.employee_id = e.manager_id
ORDER BY e.employee_id;

SELECT method, COUNT(*) AS refunds, SUM(refund_amount) AS total_refunded
FROM Refunds
GROUP BY method
ORDER BY total_refunded DESC;

SELECT category, reason, return_count
FROM (SELECT p.category, r.reason, COUNT(*) AS return_count,
             ROW_NUMBER() OVER (PARTITION BY p.category
                                ORDER BY COUNT(*) DESC, r.reason) AS rn
      FROM Returns r
      JOIN OrderItems oi ON oi.order_item_id = r.order_item_id
      JOIN Products p    ON p.product_id = oi.product_id
      GROUP BY p.category, r.reason) t
WHERE rn = 1;

WITH cust_refund AS (
  SELECT o.customer_id, SUM(rf.refund_amount) AS total_refund
  FROM Orders o
  JOIN OrderItems oi ON oi.order_id = o.order_id
  JOIN Returns r     ON r.order_item_id = oi.order_item_id
  JOIN Refunds rf    ON rf.return_id = r.return_id
  GROUP BY o.customer_id)
SELECT c.customer_name, cr.total_refund
FROM cust_refund cr
JOIN Customers c ON c.customer_id = cr.customer_id
WHERE cr.total_refund > (SELECT AVG(total_refund) FROM cust_refund)
ORDER BY cr.total_refund DESC;

SELECT p.product_id, p.product_name
FROM Products p
WHERE NOT EXISTS (SELECT 1 FROM OrderItems oi
                  JOIN Returns r ON r.order_item_id = oi.order_item_id
                  WHERE oi.product_id = p.product_id);

SELECT e.employee_name, COUNT(r.return_id) AS returns_processed,
       COALESCE(SUM(rf.refund_amount), 0) AS refund_value
FROM Employees e
LEFT JOIN Returns r  ON r.processed_by = e.employee_id
LEFT JOIN Refunds rf ON rf.return_id   = r.return_id
GROUP BY e.employee_id, e.employee_name
ORDER BY refund_value DESC, e.employee_name;

SELECT c.customer_name, COUNT(*) AS returns_made
FROM Customers c
JOIN Orders o      ON o.customer_id = c.customer_id
JOIN OrderItems oi ON oi.order_id = o.order_id
JOIN Returns r     ON r.order_item_id = oi.order_item_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) >= 2
ORDER BY returns_made DESC;

SELECT employee_id, employee_name
FROM Employees
WHERE employee_id IN (SELECT processed_by FROM Returns);

SELECT employee_id, employee_name
FROM Employees
WHERE employee_id NOT IN (SELECT processed_by FROM Returns);

SELECT e.employee_id, e.employee_name
FROM Employees e
WHERE NOT EXISTS (SELECT 1 FROM Returns r WHERE r.processed_by = e.employee_id);

SELECT employee_id, employee_name
FROM Employees
WHERE employee_id NOT IN (SELECT processed_by FROM Returns WHERE processed_by IS NOT NULL);

SELECT s.store_name, s.region_id, s.total_refund
FROM vw_StoreRefunds s
WHERE s.total_refund > ALL (SELECT o.total_refund
                            FROM vw_StoreRefunds o
                            WHERE o.region_id = s.region_id
                              AND o.store_id <> s.store_id);

SELECT s.store_name, s.region_id, s.total_refund
FROM vw_StoreRefunds s
WHERE s.total_refund < ANY (SELECT o.total_refund
                            FROM vw_StoreRefunds o
                            WHERE o.region_id = s.region_id
                              AND o.store_id <> s.store_id);

SELECT st.store_name
FROM Stores st
WHERE st.store_id IN (
        SELECT sr.store_id
        FROM (SELECT store_id, SUM(total_refund) AS total_refund
              FROM vw_StoreRefunds GROUP BY store_id) sr
        WHERE sr.total_refund > (SELECT AVG(t.total_refund)
                                 FROM (SELECT SUM(total_refund) AS total_refund
                                       FROM vw_StoreRefunds GROUP BY store_id) t));

SELECT c.customer_name
FROM Customers c
WHERE c.customer_id IN (
  SELECT o.customer_id FROM Orders o
  WHERE o.order_id IN (
    SELECT oi.order_id FROM OrderItems oi
    WHERE oi.product_id IN (
      SELECT oi2.product_id
      FROM OrderItems oi2
      LEFT JOIN (SELECT order_item_id, SUM(quantity_returned) AS u
                 FROM Returns GROUP BY order_item_id) rt
             ON rt.order_item_id = oi2.order_item_id
      GROUP BY oi2.product_id
      HAVING 100.0 * COALESCE(SUM(rt.u), 0) / SUM(oi2.quantity) > 10)))
ORDER BY c.customer_name;

IF DB_ID('RetailReturnsDB') IS NULL CREATE DATABASE RetailReturnsDB;
GO
USE RetailReturnsDB;
GO

DROP TABLE IF EXISTS ReturnFeedback;
DROP TABLE IF EXISTS Refunds;
DROP TABLE IF EXISTS Returns;
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Stores;

CREATE TABLE Stores (store_id INT PRIMARY KEY, store_name VARCHAR(50) NOT NULL,
  city VARCHAR(30) NOT NULL, region VARCHAR(10) NOT NULL);
CREATE TABLE Employees (emp_id INT PRIMARY KEY, emp_name VARCHAR(50) NOT NULL,
  store_id INT NOT NULL REFERENCES Stores(store_id),
  manager_id INT NULL REFERENCES Employees(emp_id));
CREATE TABLE Customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(50) NOT NULL);
CREATE TABLE Products (product_id INT PRIMARY KEY, product_name VARCHAR(50) NOT NULL,
  category VARCHAR(30) NOT NULL, price DECIMAL(10,2) NOT NULL);
CREATE TABLE Sales (sale_id INT PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES Customers(customer_id),
  store_id INT NOT NULL REFERENCES Stores(store_id),
  product_id INT NOT NULL REFERENCES Products(product_id),
  quantity INT NOT NULL, sale_date DATE NOT NULL);
CREATE TABLE Returns (return_id INT PRIMARY KEY,
  sale_id INT NOT NULL REFERENCES Sales(sale_id),
  return_qty INT NOT NULL, reason VARCHAR(30) NOT NULL, return_date DATE NOT NULL,
  processed_by INT NULL REFERENCES Employees(emp_id));
CREATE TABLE Refunds (refund_id INT PRIMARY KEY,
  return_id INT NOT NULL UNIQUE REFERENCES Returns(return_id),
  amount DECIMAL(10,2) NOT NULL, refund_date DATE NOT NULL);
CREATE TABLE ReturnFeedback (feedback_id INT PRIMARY KEY,
  return_id INT NOT NULL REFERENCES Returns(return_id),
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5), comments VARCHAR(100));

INSERT INTO Stores VALUES
(1,'Madurai Central','Madurai','South'),
(2,'Chennai Mall','Chennai','South'),
(3,'Coimbatore Hub','Coimbatore','South'),
(4,'Delhi Square','Delhi','North'),
(5,'Jaipur Plaza','Jaipur','North'),
(6,'Lucknow Point','Lucknow','North');
INSERT INTO Employees VALUES
(1,'Ravi Kumar',1,NULL),
(2,'Priya Sharma',1,1),
(3,'Arun Raj',2,1),
(4,'Meena Iyer',3,1),
(5,'Karan Singh',4,NULL),
(6,'Neha Verma',5,5),
(7,'Imran Ali',6,5),
(8,'Divya Nair',2,3);
INSERT INTO Customers VALUES
(1,'Anitha'),
(2,'Bala'),
(3,'Charles'),
(4,'Deepa'),
(5,'Farook'),
(6,'Gita'),
(7,'Hari'),
(8,'Isha');
INSERT INTO Products VALUES
(1,'Bluetooth Speaker','Electronics',2000),
(2,'Running Shoes','Footwear',2500),
(3,'Cotton Shirt','Apparel',800),
(4,'Mixer Grinder','Appliances',3500),
(5,'Backpack','Accessories',1200),
(6,'Water Bottle','Accessories',300);
INSERT INTO Sales VALUES
(101,1,1,1,5,'2026-09-02'),
(102,2,1,2,4,'2026-09-05'),
(103,3,2,3,20,'2026-09-08'),
(104,4,2,4,6,'2026-09-12'),
(105,5,3,5,10,'2026-09-15'),
(106,6,3,1,8,'2026-09-20'),
(107,7,4,2,9,'2026-10-01'),
(108,8,4,4,5,'2026-10-04'),
(109,1,5,3,15,'2026-10-09'),
(110,2,5,6,30,'2026-10-15'),
(111,3,6,5,12,'2026-10-21'),
(112,4,6,1,7,'2026-11-02'),
(113,5,1,3,10,'2026-11-06'),
(114,6,2,6,25,'2026-11-10'),
(115,7,3,4,9,'2026-11-18');
INSERT INTO Returns VALUES
(201,101,1,'Defective','2026-09-10',2),
(202,102,1,'Wrong size','2026-09-14',2),
(203,103,1,'Wrong size','2026-09-20',3),
(204,104,2,'Damaged','2026-09-22',8),
(205,106,1,'Defective','2026-10-02',4),
(206,107,2,'Wrong size','2026-10-11',5),
(207,108,1,'Damaged','2026-10-16',NULL),
(208,109,2,'Not as described','2026-10-19',6),
(209,111,1,'Damaged','2026-11-01',7),
(210,112,1,'Defective','2026-11-12',7),
(211,113,1,'Wrong size','2026-11-15',NULL),
(212,115,1,'Defective','2026-11-28',4);
INSERT INTO Refunds VALUES
(301,201,2000,'2026-09-13'),
(302,202,2500,'2026-09-18'),
(303,203,800,'2026-09-25'),
(304,204,7000,'2026-09-27'),
(305,205,2000,'2026-10-06'),
(306,206,5000,'2026-10-15'),
(307,208,1600,'2026-10-24'),
(308,210,2000,'2026-11-18'),
(309,212,3500,'2026-12-02');
INSERT INTO ReturnFeedback VALUES
(1,201,2,'Speaker stopped charging'),
(2,202,4,'Quick exchange desk'),
(3,204,1,'Jar arrived cracked'),
(4,205,3,'Sound was distorted'),
(5,206,4,'Size chart was wrong'),
(6,207,1,'Still waiting for refund'),
(7,208,3,'Colour differed'),
(8,210,5,'Refund was smooth'),
(9,212,2,'Motor made noise');

GO

-- ===== TASK 1: TEN BUSINESS QUESTIONS =====

-- Q1. Products with a return rate above 10 percent
SELECT p.product_name, SUM(s.quantity) AS sold_qty,
       COALESCE(SUM(r.return_qty),0) AS returned_qty,
       CAST(100.0*COALESCE(SUM(r.return_qty),0)/SUM(s.quantity) AS DECIMAL(5,2)) AS return_rate_pct
FROM Products p
JOIN Sales s ON s.product_id = p.product_id
LEFT JOIN Returns r ON r.sale_id = s.sale_id
GROUP BY p.product_id, p.product_name
HAVING 100.0*COALESCE(SUM(r.return_qty),0)/SUM(s.quantity) > 10
ORDER BY return_rate_pct DESC;

-- Q2. Customers with returns but no refund
SELECT c.customer_id, c.customer_name
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
              WHERE s.customer_id = c.customer_id)
  AND NOT EXISTS (SELECT 1 FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
                  JOIN Refunds f ON f.return_id = r.return_id
                  WHERE s.customer_id = c.customer_id)
ORDER BY c.customer_id;

-- Q3. Store with the highest refund value
SELECT TOP 1 WITH TIES st.store_name, SUM(f.amount) AS total_refund
FROM Stores st
JOIN Sales s ON s.store_id = st.store_id
JOIN Returns r ON r.sale_id = s.sale_id
JOIN Refunds f ON f.return_id = r.return_id
GROUP BY st.store_id, st.store_name
ORDER BY SUM(f.amount) DESC;

-- Q4. Employees and their managers
SELECT e.emp_name AS employee, COALESCE(m.emp_name,'No manager') AS manager
FROM Employees e
LEFT JOIN Employees m ON m.emp_id = e.manager_id
ORDER BY e.emp_id;

-- Q5. Products that were never returned
SELECT p.product_name
FROM Products p
WHERE NOT EXISTS (SELECT 1 FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
                  WHERE s.product_id = p.product_id);

-- Q6. Refund value by product category
SELECT p.category, COALESCE(SUM(f.amount),0) AS total_refund
FROM Products p
LEFT JOIN Sales s ON s.product_id = p.product_id
LEFT JOIN Returns r ON r.sale_id = s.sale_id
LEFT JOIN Refunds f ON f.return_id = r.return_id
GROUP BY p.category
ORDER BY total_refund DESC, p.category;

-- Q7. Most common return reasons
SELECT reason, COUNT(*) AS return_count, SUM(return_qty) AS units
FROM Returns
GROUP BY reason
ORDER BY return_count DESC, reason;

-- Q8. Customers with more than one return
SELECT c.customer_name, COUNT(*) AS return_count
FROM Customers c
JOIN Sales s ON s.customer_id = c.customer_id
JOIN Returns r ON r.sale_id = s.sale_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) > 1
ORDER BY return_count DESC, c.customer_name;

-- Q9. Returns still waiting for a refund
SELECT r.return_id, c.customer_name, p.product_name, r.return_date
FROM Returns r
JOIN Sales s ON s.sale_id = r.sale_id
JOIN Customers c ON c.customer_id = s.customer_id
JOIN Products p ON p.product_id = s.product_id
LEFT JOIN Refunds f ON f.return_id = r.return_id
WHERE f.refund_id IS NULL
ORDER BY r.return_id;

-- Q10. Month-wise refunds
SELECT YEAR(refund_date) AS refund_year, MONTH(refund_date) AS refund_month,
       COUNT(*) AS refunds, SUM(amount) AS total_refund
FROM Refunds
GROUP BY YEAR(refund_date), MONTH(refund_date)
ORDER BY refund_year, refund_month;

-- ===== TASK 2: IN / NOT IN, NULL PITFALL, NOT EXISTS =====

-- T2a. IN: customers who returned a product for being Defective
SELECT customer_name FROM Customers
WHERE customer_id IN (SELECT s.customer_id FROM Sales s
                      JOIN Returns r ON r.sale_id = s.sale_id
                      WHERE r.reason = 'Defective')
ORDER BY customer_id;

-- T2b. NOT IN pitfall: employees who never processed a return (wrong)
SELECT emp_id, emp_name FROM Employees
WHERE emp_id NOT IN (SELECT processed_by FROM Returns);

-- T2c. Correction using NOT EXISTS
SELECT e.emp_id, e.emp_name FROM Employees e
WHERE NOT EXISTS (SELECT 1 FROM Returns r WHERE r.processed_by = e.emp_id)
ORDER BY e.emp_id;

-- ===== TASK 3: ANY AND ALL =====

-- T3a. ANY: stores that refunded more than at least one other store in the region
WITH StoreRefund AS (
  SELECT st.store_id, st.store_name, st.region, COALESCE(SUM(f.amount),0) AS total_refund
  FROM Stores st
  LEFT JOIN Sales s ON s.store_id = st.store_id
  LEFT JOIN Returns r ON r.sale_id = s.sale_id
  LEFT JOIN Refunds f ON f.return_id = r.return_id
  GROUP BY st.store_id, st.store_name, st.region
)
SELECT a.region, a.store_name, a.total_refund
FROM StoreRefund a
WHERE a.total_refund > ANY (SELECT b.total_refund FROM StoreRefund b
                         WHERE b.region = a.region AND b.store_id <> a.store_id)
ORDER BY a.region, a.total_refund DESC;

-- T3b. ALL: stores that refunded more than every other store in the region
WITH StoreRefund AS (
  SELECT st.store_id, st.store_name, st.region, COALESCE(SUM(f.amount),0) AS total_refund
  FROM Stores st
  LEFT JOIN Sales s ON s.store_id = st.store_id
  LEFT JOIN Returns r ON r.sale_id = s.sale_id
  LEFT JOIN Refunds f ON f.return_id = r.return_id
  GROUP BY st.store_id, st.store_name, st.region
)
SELECT a.region, a.store_name, a.total_refund
FROM StoreRefund a
WHERE a.total_refund > ALL (SELECT b.total_refund FROM StoreRefund b
                         WHERE b.region = a.region AND b.store_id <> a.store_id)
ORDER BY a.region, a.total_refund DESC;

-- ===== TASK 4: NESTED SUBQUERIES =====

-- T4a. Products whose refund value is above the average product refund
SELECT p.product_name, t.total_refund
FROM Products p
JOIN (SELECT s.product_id, SUM(f.amount) AS total_refund
      FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
      JOIN Refunds f ON f.return_id = r.return_id
      GROUP BY s.product_id) t ON t.product_id = p.product_id
WHERE t.total_refund > (SELECT AVG(x.total_refund)
                        FROM (SELECT SUM(f.amount) AS total_refund
                              FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
                              JOIN Refunds f ON f.return_id = r.return_id
                              GROUP BY s.product_id) x)
ORDER BY t.total_refund DESC;

-- T4b. Customers who returned a product from the most returned category
SELECT customer_name FROM Customers
WHERE customer_id IN (
  SELECT s.customer_id FROM Sales s JOIN Returns r ON r.sale_id = s.sale_id
  WHERE s.product_id IN (
    SELECT product_id FROM Products
    WHERE category IN (
      SELECT TOP 1 WITH TIES p.category
      FROM Products p JOIN Sales s2 ON s2.product_id = p.product_id
      JOIN Returns r2 ON r2.sale_id = s2.sale_id
      GROUP BY p.category
      ORDER BY SUM(r2.return_qty) DESC)))
ORDER BY customer_id;

-- ===== TASK 5: SQL SERVER JOINS (compare with reports.js) =====

-- J1. Average feedback rating per product
SELECT p.product_name, COUNT(*) AS feedback_count,
       CAST(AVG(1.0*fb.rating) AS DECIMAL(4,2)) AS avg_rating
FROM ReturnFeedback fb
JOIN Returns r ON r.return_id = fb.return_id
JOIN Sales s ON s.sale_id = r.sale_id
JOIN Products p ON p.product_id = s.product_id
GROUP BY p.product_name
ORDER BY avg_rating, p.product_name;

-- J2. Returns with no feedback
SELECT r.return_id, r.reason
FROM Returns r
LEFT JOIN ReturnFeedback fb ON fb.return_id = r.return_id
WHERE fb.feedback_id IS NULL
ORDER BY r.return_id;

-- J3. Store-wise low ratings (3 or less) and refund value
SELECT st.store_name, COUNT(*) AS low_ratings, COALESCE(SUM(f.amount),0) AS refund_value
FROM ReturnFeedback fb
JOIN Returns r ON r.return_id = fb.return_id
JOIN Sales s ON s.sale_id = r.sale_id
JOIN Stores st ON st.store_id = s.store_id
LEFT JOIN Refunds f ON f.return_id = r.return_id
WHERE fb.rating <= 3
GROUP BY st.store_name
ORDER BY low_ratings DESC, st.store_name;
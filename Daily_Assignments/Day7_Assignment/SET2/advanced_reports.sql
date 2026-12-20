DROP TABLE IF EXISTS guarantor;
DROP TABLE IF EXISTS repayment;
DROP TABLE IF EXISTS loan;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS branch;

CREATE TABLE branch (
  branch_id   INT PRIMARY KEY,
  branch_name VARCHAR(50) NOT NULL,
  city        VARCHAR(50)
);
CREATE TABLE customer (
  customer_id INT PRIMARY KEY,
  full_name   VARCHAR(80) NOT NULL,
  city        VARCHAR(50)
);
CREATE TABLE loan (
  loan_id       INT PRIMARY KEY,
  customer_id   INT NOT NULL,
  branch_id     INT NOT NULL,
  principal     DECIMAL(12,2) NOT NULL CHECK (principal > 0),
  interest_rate DECIMAL(5,2)  NOT NULL,
  start_date    DATE NOT NULL,
  term_months   INT  NOT NULL,
  status        VARCHAR(10) NOT NULL CHECK (status IN ('ACTIVE','CLOSED','DEFAULT')),
  FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
  FOREIGN KEY (branch_id)   REFERENCES branch(branch_id)
);
CREATE TABLE repayment (
  repayment_id INT PRIMARY KEY,
  loan_id      INT NOT NULL,
  due_date     DATE NOT NULL,
  amount_due   DECIMAL(12,2) NOT NULL,
  paid_date    DATE NULL,
  amount_paid  DECIMAL(12,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (loan_id) REFERENCES loan(loan_id)
);
CREATE TABLE guarantor (
  guarantor_id INT PRIMARY KEY,
  loan_id      INT NOT NULL,
  customer_id  INT NOT NULL,
  FOREIGN KEY (loan_id)     REFERENCES loan(loan_id),
  FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);
CREATE INDEX ix_loan_customer ON loan(customer_id);
CREATE INDEX ix_loan_branch   ON loan(branch_id);
CREATE INDEX ix_rep_loan_paid ON repayment(loan_id, paid_date);

INSERT INTO branch VALUES (1,'Anna Nagar','Chennai'),(2,'RS Puram','Coimbatore'),
                          (3,'T Nagar','Chennai'),(4,'Salem Main','Salem');
INSERT INTO customer VALUES (1,'Arun Kumar','Chennai'),(2,'Bhavani S','Coimbatore'),
  (3,'Chitra R','Salem'),(4,'Dinesh P','Chennai'),(5,'Eswari M','Madurai'),(6,'Farook A','Trichy');
INSERT INTO loan VALUES
 (1,1,1,500000,9.5, CURRENT_DATE - INTERVAL 240 DAY,36,'ACTIVE'),
 (2,1,2,200000,10.0,CURRENT_DATE - INTERVAL 120 DAY,24,'ACTIVE'),
 (3,2,1,300000,9.0, CURRENT_DATE - INTERVAL 200 DAY,24,'ACTIVE'),
 (4,3,2,150000,11.0,CURRENT_DATE - INTERVAL 90 DAY, 12,'ACTIVE'),
 (5,4,3,900000,8.5, CURRENT_DATE - INTERVAL 210 DAY,60,'ACTIVE'),
 (6,5,3,100000,10.5,CURRENT_DATE - INTERVAL 320 DAY,12,'CLOSED'),
 (7,2,3, 50000,12.0,CURRENT_DATE - INTERVAL 150 DAY,12,'ACTIVE');
INSERT INTO guarantor VALUES (1,1,2),(2,3,1),(3,4,6),(4,5,3),(5,6,6);
INSERT INTO repayment VALUES
 (1,1,CURRENT_DATE - INTERVAL 210 DAY,10000,CURRENT_DATE - INTERVAL 208 DAY,10000),
 (2,1,CURRENT_DATE - INTERVAL 180 DAY,10000,NULL,0),
 (3,1,CURRENT_DATE - INTERVAL 150 DAY,10000,NULL,0),
 (4,1,CURRENT_DATE - INTERVAL 120 DAY,10000,NULL,0),
 (5,1,CURRENT_DATE - INTERVAL 90 DAY, 10000,NULL,0),
 (6,1,CURRENT_DATE - INTERVAL 60 DAY, 10000,NULL,0),
 (7,1,CURRENT_DATE - INTERVAL 30 DAY, 10000,NULL,0),
 (8,2,CURRENT_DATE - INTERVAL 30 DAY,  5000,CURRENT_DATE - INTERVAL 20 DAY,5000),
 (9,3,CURRENT_DATE - INTERVAL 100 DAY, 8000,CURRENT_DATE - INTERVAL 95 DAY,8000),
 (10,3,CURRENT_DATE - INTERVAL 75 DAY, 8000,CURRENT_DATE - INTERVAL 75 DAY,8000),
 (11,4,CURRENT_DATE - INTERVAL 40 DAY, 4000,CURRENT_DATE - INTERVAL 38 DAY,4000),
 (12,4,CURRENT_DATE - INTERVAL 10 DAY, 4000,NULL,0),
 (13,5,CURRENT_DATE - INTERVAL 200 DAY,20000,CURRENT_DATE - INTERVAL 199 DAY,20000),
 (14,5,CURRENT_DATE - INTERVAL 170 DAY,20000,NULL,0),
 (15,5,CURRENT_DATE - INTERVAL 140 DAY,20000,NULL,0),
 (16,5,CURRENT_DATE - INTERVAL 110 DAY,20000,NULL,0),
 (17,5,CURRENT_DATE - INTERVAL 80 DAY, 20000,NULL,0),
 (18,6,CURRENT_DATE - INTERVAL 300 DAY, 5000,CURRENT_DATE - INTERVAL 299 DAY,5000);

SELECT l.loan_id, c.full_name, COUNT(*) AS overdue_instalments,
       SUM(r.amount_due) AS overdue_amount
FROM loan l
JOIN customer  c ON c.customer_id = l.customer_id
JOIN repayment r ON r.loan_id = l.loan_id
                AND r.paid_date IS NULL
                AND r.due_date < CURRENT_DATE
GROUP BY l.loan_id, c.full_name
HAVING COUNT(*) > 3
ORDER BY overdue_instalments DESC;

SELECT c.customer_id, c.full_name,
       COUNT(DISTINCT l.branch_id) AS branches,
       GROUP_CONCAT(DISTINCT b.branch_name ORDER BY b.branch_name SEPARATOR ', ') AS branch_names
FROM customer c
JOIN loan   l ON l.customer_id = c.customer_id
JOIN branch b ON b.branch_id   = l.branch_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

SELECT DISTINCT gc.customer_id AS guarantor_id, gc.full_name AS guarantor,
       l_g.loan_id   AS loan_guaranteed, bc.full_name AS guaranteed_borrower,
       l_own.loan_id AS guarantors_own_loan
FROM guarantor g
JOIN customer gc    ON gc.customer_id = g.customer_id
JOIN loan     l_g   ON l_g.loan_id    = g.loan_id
JOIN customer bc    ON bc.customer_id = l_g.customer_id
JOIN loan     l_own ON l_own.customer_id = gc.customer_id
ORDER BY guarantor_id, loan_guaranteed;

SELECT b.branch_id, b.branch_name
FROM branch b
LEFT JOIN loan l ON l.branch_id = b.branch_id
WHERE l.loan_id IS NULL;

WITH paid AS (
  SELECT loan_id, SUM(amount_paid) AS collected FROM repayment GROUP BY loan_id
)
SELECT b.branch_name, COUNT(l.loan_id) AS loans,
       COALESCE(SUM(l.principal),0)  AS total_principal,
       COALESCE(SUM(p.collected),0)  AS total_collected
FROM branch b
LEFT JOIN loan l ON l.branch_id = b.branch_id
LEFT JOIN paid p ON p.loan_id   = l.loan_id
GROUP BY b.branch_name
ORDER BY total_principal DESC;

WITH ce AS (
  SELECT branch_id, customer_id, SUM(principal) AS exposure
  FROM loan GROUP BY branch_id, customer_id
), ranked AS (
  SELECT ce.*, RANK() OVER (PARTITION BY branch_id ORDER BY exposure DESC) AS rk FROM ce
)
SELECT b.branch_name, c.full_name, r.exposure
FROM ranked r
JOIN branch   b ON b.branch_id   = r.branch_id
JOIN customer c ON c.customer_id = r.customer_id
WHERE r.rk = 1;

SELECT l.loan_id, c.full_name, l.principal
FROM loan l
JOIN customer c ON c.customer_id = l.customer_id
LEFT JOIN guarantor g ON g.loan_id = l.loan_id
WHERE g.guarantor_id IS NULL;

SELECT DATE_SUB(paid_date, INTERVAL (DAYOFMONTH(paid_date) - 1) DAY) AS month_start,
       SUM(amount_paid) AS collected
FROM repayment
WHERE paid_date >= DATE_SUB(DATE_SUB(CURRENT_DATE, INTERVAL (DAYOFMONTH(CURRENT_DATE) - 1) DAY), INTERVAL 5 MONTH)
GROUP BY month_start
ORDER BY month_start;

SELECT b.branch_name,
       COUNT(DISTINCT l.loan_id) AS total_loans,
       COUNT(DISTINCT CASE WHEN r.paid_date IS NULL AND r.due_date < CURRENT_DATE - INTERVAL 30 DAY
                           THEN l.loan_id END) AS delinquent_loans,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN r.paid_date IS NULL
                                          AND r.due_date < CURRENT_DATE - INTERVAL 30 DAY THEN l.loan_id END)
             / NULLIF(COUNT(DISTINCT l.loan_id),0), 1) AS delinquency_pct
FROM branch b
LEFT JOIN loan l      ON l.branch_id = b.branch_id
LEFT JOIN repayment r ON r.loan_id   = l.loan_id
GROUP BY b.branch_name
ORDER BY delinquency_pct DESC;

SELECT b.branch_name, ROUND(AVG(DATEDIFF(r.paid_date, r.due_date)), 1) AS avg_days_late
FROM repayment r
JOIN loan   l ON l.loan_id   = r.loan_id
JOIN branch b ON b.branch_id = l.branch_id
WHERE r.paid_date IS NOT NULL
GROUP BY b.branch_name
ORDER BY avg_days_late DESC;

SELECT l.branch_id, b.branch_name, l.customer_id, c.full_name,
       SUM(l.principal) AS exposure_in_branch
FROM loan l
JOIN branch   b ON b.branch_id   = l.branch_id
JOIN customer c ON c.customer_id = l.customer_id
GROUP BY l.branch_id, b.branch_name, l.customer_id, c.full_name
HAVING SUM(l.principal) > (
        SELECT SUM(l2.principal) / COUNT(DISTINCT l2.customer_id)
        FROM loan l2
        WHERE l2.branch_id = l.branch_id )
ORDER BY l.branch_id, exposure_in_branch DESC;

SELECT c.customer_id, c.full_name, SUM(l.principal) AS total_exposure
FROM customer c
JOIN loan l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(l.principal) > (
        SELECT AVG(t.total)
        FROM (SELECT SUM(principal) AS total FROM loan GROUP BY customer_id) t )
ORDER BY total_exposure DESC;

SELECT c.customer_id, c.full_name
FROM customer c
WHERE EXISTS (SELECT 1 FROM loan l
              WHERE l.customer_id = c.customer_id AND l.status = 'ACTIVE')
  AND NOT EXISTS (SELECT 1
                  FROM loan l
                  JOIN repayment r ON r.loan_id = l.loan_id
                  WHERE l.customer_id = c.customer_id
                    AND r.paid_date >= CURRENT_DATE - INTERVAL 60 DAY);

SELECT l.loan_id, l.customer_id
FROM loan l
WHERE l.status = 'ACTIVE'
  AND NOT EXISTS (SELECT 1 FROM repayment r
                  WHERE r.loan_id = l.loan_id
                    AND r.paid_date >= CURRENT_DATE - INTERVAL 60 DAY);

SELECT b.branch_id, b.branch_name, MAX(l.principal) AS branch_max_loan
FROM branch b
JOIN loan l ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.principal) > (
        SELECT AVG(m.max_principal)
        FROM (SELECT MAX(principal) AS max_principal
              FROM loan
              GROUP BY branch_id) m );

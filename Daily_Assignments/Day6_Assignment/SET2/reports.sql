-- 1. TABLE CREATION
DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS premiums;
DROP TABLE IF EXISTS policies;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS agents;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id    INT           NOT NULL PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    date_of_birth  DATE          NOT NULL
) ENGINE=InnoDB;

CREATE TABLE agents (
    agent_id    INT           NOT NULL PRIMARY KEY,
    agent_name  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id    INT           NOT NULL PRIMARY KEY,
    product_name  VARCHAR(50)  NOT NULL
) ENGINE=InnoDB;

CREATE TABLE policies (
    policy_id       INT           NOT NULL PRIMARY KEY,
    policy_number   VARCHAR(20)   NOT NULL UNIQUE,
    customer_id     INT           NOT NULL,
    product_id      INT           NOT NULL,
    agent_id        INT           NOT NULL,
    start_date      DATE          NOT NULL,
    end_date        DATE          NOT NULL,
    status          VARCHAR(10)   NOT NULL
                    CHECK (status IN ('ACTIVE','EXPIRED','CANCELLED')),
    annual_premium  DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_policies_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_policies_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_policies_agent FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
) ENGINE=InnoDB;

CREATE TABLE premiums (
    premium_id  INT           NOT NULL PRIMARY KEY,
    policy_id   INT           NOT NULL,
    due_date    DATE          NOT NULL,
    paid_date   DATE          NULL,
    amount      DECIMAL(12,2) NOT NULL,
    status      VARCHAR(10)   NOT NULL CHECK (status IN ('PAID','PENDING')),
    CONSTRAINT fk_premiums_policy FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;

CREATE TABLE claims (
    claim_id         INT           NOT NULL PRIMARY KEY,
    policy_id        INT           NOT NULL,
    claim_date       DATE          NOT NULL,
    settled_date     DATE          NULL,
    claimed_amount   DECIMAL(12,2) NOT NULL,
    approved_amount  DECIMAL(12,2) NULL,
    status           VARCHAR(10)   NOT NULL
                     CHECK (status IN ('OPEN','SETTLED','REJECTED')),
    CONSTRAINT fk_claims_policy FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;
-- 2. SAMPLE DATA
INSERT INTO customers (customer_id, full_name, date_of_birth) VALUES
(1, 'Arjun Mehta',   '1985-03-12'),
(2, 'Bhavna Shah',   '1999-07-30'),
(3, 'Charan Reddy',  '1972-11-05'),
(4, 'Divya Iyer',    '1990-01-18'),
(5, 'Elan Murugan',  '1963-09-09'),
(6, 'Fatima Khan',   '2003-05-21'),
(7, 'Gopal Nair',    '1958-12-25');

INSERT INTO agents (agent_id, agent_name) VALUES
(1, 'Anita Rao'), (2, 'Bala Kumar'), (3, 'Chitra Devi'),
(4, 'Dinesh Nair'), (5, 'Esha Menon'), (6, 'Farook Ali');

INSERT INTO products (product_id, product_name) VALUES
(1, 'Motor'), (2, 'Health'), (3, 'Home'), (4, 'Life');

INSERT INTO policies
(policy_id, policy_number, customer_id, product_id, agent_id, start_date, end_date, status, annual_premium) VALUES
( 1, 'MOT-2026-000101', 1, 1, 1, '2026-01-05', '2027-01-04', 'ACTIVE',    12000.00),
( 2, 'HLT-2026-000102', 1, 2, 2, '2026-03-10', '2027-03-09', 'ACTIVE',    18000.00),
( 3, 'MOT-2026-000103', 2, 1, 1, '2026-02-15', '2027-02-14', 'ACTIVE',     9500.00),
( 4, 'HOM-2025-000104', 3, 3, 3, '2025-12-28', '2026-12-27', 'ACTIVE',     7000.00),
( 5, 'LIF-2022-000105', 3, 4, 3, '2022-06-01', '2032-05-31', 'ACTIVE',    30000.00),
( 6, 'HLT-2026-000106', 4, 2, 4, '2026-05-20', '2027-05-19', 'ACTIVE',    16000.00),
( 7, 'MOT-2025-000107', 5, 1, 2, '2025-11-30', '2026-11-29', 'EXPIRED',   11000.00),
( 8, 'LIF-2026-000108', 5, 4, 5, '2026-08-01', '2036-07-31', 'ACTIVE',    25000.00),
( 9, 'HOM-2026-000109', 6, 3, 6, '2026-12-01', '2027-11-30', 'ACTIVE',     6000.00),
(10, 'MOT-2026-000110', 7, 1, 1, '2026-12-10', '2027-12-09', 'ACTIVE',    10500.00),
(11, 'HLT-2025-000111', 7, 2, 4, '2025-12-15', '2026-12-14', 'EXPIRED',   17000.00),
(12, 'MOT-2026-000112', 2, 1, 2, '2026-12-18', '2027-12-17', 'ACTIVE',     9000.00),
(13, 'MOT-2026-000113', 4, 1, 5, '2026-04-01', '2027-03-31', 'CANCELLED',  8000.00);

INSERT INTO premiums (premium_id, policy_id, due_date, paid_date, amount, status) VALUES
( 1,  1, '2026-01-05', '2026-01-04', 12000.00, 'PAID'),
( 2,  2, '2026-03-10', '2026-03-10',  9000.00, 'PAID'),
( 3,  2, '2026-09-10', '2026-09-09',  9000.00, 'PAID'),
( 4,  3, '2026-02-15', '2026-02-15',  9500.00, 'PAID'),
( 5,  4, '2025-12-28', '2025-12-27',  7000.00, 'PAID'),
( 6,  5, '2026-06-01', '2026-06-01', 30000.00, 'PAID'),
( 7,  6, '2026-05-20', '2026-05-21',  8000.00, 'PAID'),
( 8,  6, '2026-11-20', NULL,          8000.00, 'PENDING'),
( 9,  7, '2025-11-30', '2025-11-30', 11000.00, 'PAID'),
(10,  8, '2026-08-01', '2026-08-02', 25000.00, 'PAID'),
(11,  9, '2026-12-01', '2026-12-01',  6000.00, 'PAID'),
(12, 10, '2026-12-10', '2026-12-10', 10500.00, 'PAID'),
(13, 11, '2025-12-15', '2025-12-15', 17000.00, 'PAID'),
(14, 12, '2026-12-18', '2026-12-18',  9000.00, 'PAID'),
(15, 13, '2026-04-01', '2026-04-01',  8000.00, 'PAID');

INSERT INTO claims
(claim_id, policy_id, claim_date, settled_date, claimed_amount, approved_amount, status) VALUES
(1,  1, '2026-04-10', '2026-04-25', 20000.00, 18000.00, 'SETTLED'),
(2,  2, '2026-06-02', '2026-06-20', 25000.00, 20000.00, 'SETTLED'),
(3,  3, '2026-07-15', NULL,         15000.00, NULL,     'OPEN'),
(4,  4, '2026-03-01', NULL,         12000.00,     0.00, 'REJECTED'),
(5,  7, '2026-01-12', '2026-02-11', 25000.00, 22000.00, 'SETTLED'),
(6, 11, '2026-02-20', '2026-03-10', 14000.00, 12000.00, 'SETTLED'),
(7,  1, '2026-09-05', '2026-09-15',  9000.00,  9000.00, 'SETTLED'),
(8,  6, '2026-10-10', NULL,         22000.00, NULL,     'OPEN');
-- 3. REPORT QUERIES
SET @AsOf = '2026-12-20';

-- Q1. POLICIES EXPIRING IN THE NEXT 30 DAYS
SELECT  p.policy_number,
        c.full_name                              AS customer_name,
        pr.product_name,
        a.agent_name,
        p.end_date,
        DATEDIFF(p.end_date, @AsOf)         AS days_to_expiry,
        p.annual_premium
FROM    policies  p
JOIN    customers c  ON c.customer_id = p.customer_id
JOIN    products  pr ON pr.product_id = p.product_id
JOIN    agents    a  ON a.agent_id    = p.agent_id
WHERE   p.status = 'ACTIVE'
  AND   p.end_date BETWEEN @AsOf AND DATE_ADD(@AsOf, INTERVAL 30 DAY)
ORDER BY p.end_date;

-- Q2. PREMIUM COLLECTED PER PRODUCT
SELECT  pr.product_name,
        COUNT(CASE WHEN m.status = 'PAID' THEN 1 END)                     AS paid_instalments,
        COALESCE(SUM(CASE WHEN m.status = 'PAID'    THEN m.amount END), 0) AS collected_premium,
        COALESCE(SUM(CASE WHEN m.status = 'PENDING' THEN m.amount END), 0) AS outstanding_premium
FROM    products pr
LEFT JOIN policies p ON p.product_id = pr.product_id
LEFT JOIN premiums m ON m.policy_id  = p.policy_id
GROUP BY pr.product_name
ORDER BY collected_premium DESC;

-- Q3. CUSTOMERS WITH MORE THAN ONE ACTIVE POLICY
SELECT  c.customer_id,
        c.full_name,
        COUNT(*)                                                     AS active_policies,
        SUM(p.annual_premium)                                        AS total_annual_premium,
        GROUP_CONCAT(p.policy_number ORDER BY p.policy_id SEPARATOR ', ') AS policy_numbers
FROM    customers c
JOIN    policies  p ON p.customer_id = c.customer_id
WHERE   p.status = 'ACTIVE'
GROUP BY c.customer_id, c.full_name
HAVING  COUNT(*) > 1
ORDER BY active_policies DESC, total_annual_premium DESC;

-- Q4. CLAIM RATIO PER PRODUCT
WITH prem AS (
    SELECT  p.product_id, SUM(m.amount) AS collected
    FROM    policies p
    JOIN    premiums m ON m.policy_id = p.policy_id
    WHERE   m.status = 'PAID'
    GROUP BY p.product_id
),
clm AS (
    SELECT  p.product_id,
            COUNT(*) AS claims_filed,
            SUM(CASE WHEN cl.status = 'SETTLED' THEN cl.approved_amount ELSE 0 END) AS settled_amount
    FROM    policies p
    JOIN    claims   cl ON cl.policy_id = p.policy_id
    GROUP BY p.product_id
)
SELECT  pr.product_name,
        COALESCE(prem.collected, 0)       AS collected_premium,
        COALESCE(clm.claims_filed, 0)     AS claims_filed,
        COALESCE(clm.settled_amount, 0)   AS settled_claims_amount,
        CAST(100.0 * COALESCE(clm.settled_amount, 0)
             / NULLIF(prem.collected, 0) AS DECIMAL(7,2)) AS claim_ratio_pct
FROM    products pr
LEFT JOIN prem ON prem.product_id = pr.product_id
LEFT JOIN clm  ON clm.product_id  = pr.product_id
ORDER BY claim_ratio_pct DESC, pr.product_name;

-- Q5. POLICIES WITHOUT CLAIMS
SELECT  p.policy_number,
        c.full_name       AS customer_name,
        pr.product_name,
        p.status,
        p.annual_premium
FROM    policies  p
JOIN    customers c  ON c.customer_id = p.customer_id
JOIN    products  pr ON pr.product_id = p.product_id
WHERE   NOT EXISTS (SELECT 1 FROM claims cl WHERE cl.policy_id = p.policy_id)
ORDER BY p.policy_id;

-- Q6. AVERAGE PREMIUM BY CUSTOMER AGE BAND
WITH cust_age AS (
    SELECT  customer_id,
            TIMESTAMPDIFF(YEAR, date_of_birth, @AsOf)
            - CASE WHEN DATE_ADD(date_of_birth, INTERVAL TIMESTAMPDIFF(YEAR, date_of_birth, @AsOf) YEAR) > @AsOf
                   THEN 1 ELSE 0 END AS age
    FROM    customers
),
banded AS (
    SELECT  ca.customer_id,
            ca.age,
            p.annual_premium,
            CASE WHEN ca.age < 26 THEN '18-25'
                 WHEN ca.age < 36 THEN '26-35'
                 WHEN ca.age < 46 THEN '36-45'
                 WHEN ca.age < 56 THEN '46-55'
                 WHEN ca.age < 66 THEN '56-65'
                 ELSE '66+' END AS age_band
    FROM    cust_age ca
    JOIN    policies p ON p.customer_id = ca.customer_id
    WHERE   p.status = 'ACTIVE'
)
SELECT  age_band,
        COUNT(DISTINCT customer_id)                                          AS customers,
        COUNT(*)                                                             AS active_policies,
        CAST(AVG(CAST(annual_premium AS DECIMAL(12,2))) AS DECIMAL(12,2))    AS avg_annual_premium
FROM    banded
GROUP BY age_band
ORDER BY MIN(age);

-- Q7. MONTHLY NEW POLICIES
SELECT  DATE_FORMAT(p.start_date, '%Y-%m')  AS policy_month,
        COUNT(*)                             AS new_policies,
        SUM(p.annual_premium)                AS premium_written
FROM    policies p
WHERE   p.start_date >= DATE_SUB(DATE_FORMAT(@AsOf, '%Y-%m-01'), INTERVAL 11 MONTH)
  AND   p.start_date <= @AsOf
GROUP BY DATE_FORMAT(p.start_date, '%Y-%m')
ORDER BY policy_month;

-- Q8. TOP 5 AGENTS BY PREMIUM COLLECTED
SELECT
        a.agent_id,
        a.agent_name,
        COUNT(DISTINCT p.policy_id)  AS policies_sold,
        SUM(m.amount)                AS premium_collected
FROM    agents a
JOIN    policies p ON p.agent_id  = a.agent_id
JOIN    premiums m ON m.policy_id = p.policy_id
WHERE   m.status = 'PAID'
GROUP BY a.agent_id, a.agent_name
ORDER BY premium_collected DESC
LIMIT 5;

-- Q9. POLICY AGE BANDS AND MASKED POLICY NUMBERS
SELECT  p.policy_number,
        CONCAT(LEFT(p.policy_number, 3), REPEAT('*', CHAR_LENGTH(p.policy_number) - 6), RIGHT(p.policy_number, 3))                    AS masked_policy_number,
        p.start_date,
        DATEDIFF(@AsOf, p.start_date)               AS policy_age_days,
        CASE WHEN p.start_date >  DATE_SUB(@AsOf, INTERVAL 6 MONTH) THEN 'Under 6 months'
             WHEN p.start_date >  DATE_SUB(@AsOf, INTERVAL 12 MONTH) THEN '6-12 months'
             WHEN p.start_date >  DATE_SUB(@AsOf, INTERVAL 3 YEAR) THEN '1-3 years'
             ELSE '3+ years' END                         AS policy_age_band
FROM    policies p
ORDER BY p.policy_id;

-- 4. WHERE VS HAVING
SELECT  c.customer_id,
        c.full_name,
        COUNT(*)              AS policies_any_status,
        SUM(p.annual_premium) AS total_annual_premium
FROM    customers c
JOIN    policies  p ON p.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING  COUNT(*) > 1
ORDER BY c.customer_id;

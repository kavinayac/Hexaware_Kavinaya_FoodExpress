SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS delivery_events, shipments, employees, customers, carriers, hubs;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE hubs (
    hub_id    INT PRIMARY KEY,
    hub_name  VARCHAR(50) NOT NULL,
    city      VARCHAR(50)
);

CREATE TABLE carriers (
    carrier_id   INT PRIMARY KEY,
    carrier_name VARCHAR(50) NOT NULL
);

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL
);

CREATE TABLE employees (
    employee_id   INT PRIMARY KEY,
    emp_name      VARCHAR(50) NOT NULL,
    supervisor_id INT,
    hub_id        INT,
    FOREIGN KEY (supervisor_id) REFERENCES employees(employee_id),
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id)
);

CREATE TABLE shipments (
    shipment_id    INT PRIMARY KEY,
    customer_id    INT NOT NULL,
    carrier_id     INT NOT NULL,
    origin_hub_id  INT NOT NULL,
    dest_hub_id    INT NOT NULL,
    ship_date      DATE NOT NULL,
    promised_date  DATE NOT NULL,
    delivered_date DATE,
    cost           DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id)   REFERENCES customers(customer_id),
    FOREIGN KEY (carrier_id)    REFERENCES carriers(carrier_id),
    FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (dest_hub_id)   REFERENCES hubs(hub_id)
);

CREATE TABLE delivery_events (
    event_id    INT PRIMARY KEY,
    shipment_id INT NOT NULL,
    hub_id      INT,
    event_type  VARCHAR(30) NOT NULL,
    event_time  DATETIME NOT NULL,
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id),
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id)
);

INSERT INTO hubs VALUES
 (1,'Chennai Hub','Chennai'), (2,'Mumbai Hub','Mumbai'), (3,'Delhi Hub','Delhi'),
 (4,'Bengaluru Hub','Bengaluru'), (5,'Kolkata Hub','Kolkata');

INSERT INTO carriers VALUES (1,'SwiftLine'), (2,'BlueArrow'), (3,'TransGo');

INSERT INTO customers VALUES
 (1,'Acme Traders'), (2,'Bright Textiles'), (3,'Coastal Foods'), (4,'Delta Pharma');

INSERT INTO employees VALUES
 (1,'Meera',NULL,1), (2,'Ravi',1,1), (3,'Anita',1,2), (4,'Karthik',2,1), (5,'Sana',2,1);

INSERT INTO shipments VALUES
 (1,1,1,1,2,'2026-11-01','2026-11-04','2026-11-08',1200),
 (2,1,2,1,3,'2026-11-02','2026-11-05','2026-11-05',1500),
 (3,1,1,2,4,'2026-11-03','2026-11-06','2026-11-07', 900),
 (4,1,3,3,1,'2026-11-04','2026-11-08','2026-11-09',1800),
 (5,1,2,4,5,'2026-11-05','2026-11-09','2026-11-14',2100),
 (6,2,1,1,2,'2026-11-06','2026-11-09','2026-11-13', 700),
 (7,2,3,2,1,'2026-11-07','2026-11-10','2026-11-10',1100),
 (8,3,2,3,5,'2026-11-08','2026-11-12',NULL        ,1600),
 (9,3,3,1,2,'2026-11-09','2026-11-12','2026-11-12',1300),
 (10,2,2,4,3,'2026-11-10','2026-11-13','2026-11-18', 950);

INSERT INTO delivery_events VALUES
 (1,1,1,'PICKED_UP','2026-11-01 09:00'), (2,1,2,'IN_TRANSIT','2026-11-05 14:00'),
 (3,1,2,'DELIVERED','2026-11-08 11:00'), (4,2,1,'PICKED_UP','2026-11-02 10:00'),
 (5,2,3,'DELIVERED','2026-11-05 16:00'), (6,3,2,'PICKED_UP','2026-11-03 08:30'),
 (7,4,3,'PICKED_UP','2026-11-04 12:00'), (8,5,4,'PICKED_UP','2026-11-05 07:45'),
 (9,6,1,'PICKED_UP','2026-11-06 09:15'), (10,7,2,'PICKED_UP','2026-11-07 10:20'),
 (11,8,3,'PICKED_UP','2026-11-08 13:00');

SELECT s.shipment_id, c.carrier_name, s.promised_date, s.delivered_date,
       (DATEDIFF(s.delivered_date, s.promised_date)) AS delay_days
FROM   shipments s
INNER JOIN carriers c ON c.carrier_id = s.carrier_id
WHERE  DATEDIFF(s.delivered_date, s.promised_date) > 2
ORDER  BY delay_days DESC;

SELECT h.hub_id, h.hub_name
FROM   hubs h
LEFT JOIN shipments s ON s.origin_hub_id = h.hub_id
WHERE  s.shipment_id IS NULL;

SELECT e.employee_id, e.emp_name AS employee, m.emp_name AS supervisor
FROM   employees e
LEFT JOIN employees m ON m.employee_id = e.supervisor_id
ORDER  BY e.employee_id;

WITH o AS (
    SELECT origin_hub_id AS hub_id, COUNT(*) AS outbound
    FROM shipments GROUP BY origin_hub_id
),
i AS (
    SELECT dest_hub_id AS hub_id, COUNT(*) AS inbound
    FROM shipments GROUP BY dest_hub_id
)
SELECT h.hub_name,
       COALESCE(x.outbound, 0) AS outbound_shipments,
       COALESCE(x.inbound, 0)  AS inbound_shipments
FROM (
    SELECT o.hub_id, o.outbound, i.inbound
    FROM o LEFT JOIN i ON i.hub_id = o.hub_id
    UNION ALL
    SELECT i.hub_id, o.outbound, i.inbound
    FROM o RIGHT JOIN i ON i.hub_id = o.hub_id
    WHERE o.hub_id IS NULL
) x
INNER JOIN hubs h ON h.hub_id = x.hub_id
ORDER BY h.hub_name;

SELECT cu.customer_name, ca.carrier_name,
       COUNT(*) AS shipments, SUM(s.cost) AS total_cost
FROM   shipments s
INNER JOIN customers cu ON cu.customer_id = s.customer_id
INNER JOIN carriers  ca ON ca.carrier_id  = s.carrier_id
GROUP  BY cu.customer_name, ca.carrier_name
ORDER  BY cu.customer_name, total_cost DESC;

SELECT cu.customer_name, COUNT(s.shipment_id) AS shipments,
       COALESCE(SUM(s.cost), 0) AS total_cost
FROM   customers cu
LEFT JOIN shipments s ON s.customer_id = cu.customer_id
GROUP  BY cu.customer_name
ORDER  BY total_cost DESC;

SELECT s.shipment_id, ho.hub_name AS origin, hd.hub_name AS destination, s.cost
FROM   shipments s
INNER JOIN hubs ho ON ho.hub_id = s.origin_hub_id
INNER JOIN hubs hd ON hd.hub_id = s.dest_hub_id
ORDER  BY s.shipment_id;

SELECT s.shipment_id, s.ship_date, s.delivered_date
FROM   shipments s
LEFT JOIN delivery_events e ON e.shipment_id = s.shipment_id
WHERE  e.event_id IS NULL;

SELECT a.emp_name AS employee_a, b.emp_name AS employee_b, m.emp_name AS shared_supervisor
FROM   employees a
INNER JOIN employees b ON b.supervisor_id = a.supervisor_id
                      AND a.employee_id < b.employee_id
INNER JOIN employees m ON m.employee_id = a.supervisor_id;

SELECT s.shipment_id AS shipment_side, e.event_id AS event_side,
       'Shipment has no events' AS issue
FROM   shipments s
LEFT JOIN delivery_events e ON e.shipment_id = s.shipment_id
WHERE  e.event_id IS NULL
UNION ALL
SELECT s.shipment_id, e.event_id, 'Orphan event'
FROM   shipments s
RIGHT JOIN delivery_events e ON e.shipment_id = s.shipment_id
WHERE  s.shipment_id IS NULL;

SELECT c.customer_id, c.customer_name
FROM   customers c
WHERE  NOT EXISTS (
         SELECT 1 FROM hubs h
         WHERE NOT EXISTS (
                 SELECT 1 FROM shipments s
                 WHERE s.customer_id = c.customer_id
                   AND s.dest_hub_id = h.hub_id));

SELECT ca.carrier_name,
       ROUND(AVG(DATEDIFF(s.delivered_date, s.promised_date)), 2) AS avg_delay
FROM   shipments s
INNER JOIN carriers ca ON ca.carrier_id = s.carrier_id
WHERE  s.delivered_date IS NOT NULL
GROUP  BY ca.carrier_name
HAVING AVG(DATEDIFF(s.delivered_date, s.promised_date)) >
       (SELECT AVG(DATEDIFF(delivered_date, promised_date))
        FROM   shipments WHERE delivered_date IS NOT NULL);

SELECT customer_name
FROM   customers
WHERE  customer_id IN (
         SELECT customer_id FROM shipments
         WHERE  carrier_id IN (SELECT carrier_id FROM shipments
                               WHERE DATEDIFF(delivered_date, promised_date) > 2));

SELECT h.hub_name
FROM   hubs h
WHERE  EXISTS (SELECT 1 FROM shipments s
               WHERE s.dest_hub_id = h.hub_id
                 AND DATEDIFF(s.delivered_date, s.promised_date) > 0);

SELECT shipment_id, cost
FROM   shipments
WHERE  cost > ANY (SELECT s2.cost FROM shipments s2
                   INNER JOIN carriers c ON c.carrier_id = s2.carrier_id
                   WHERE c.carrier_name = 'TransGo');

SELECT s.origin_hub_id, s.shipment_id, s.cost
FROM   shipments s
WHERE  s.cost >= ALL (SELECT x.cost FROM shipments x
                      WHERE  x.origin_hub_id = s.origin_hub_id);

SELECT DISTINCT cu.customer_name
FROM   customers cu
INNER JOIN shipments s ON s.customer_id = cu.customer_id
INNER JOIN (SELECT DISTINCT carrier_id
            FROM   shipments
            WHERE  DATEDIFF(delivered_date, promised_date) > 2) dc
        ON dc.carrier_id = s.carrier_id;

SELECT ca.carrier_name,
       ROUND(AVG(DATEDIFF(s.delivered_date, s.promised_date)), 2) AS avg_delay
FROM   shipments s
INNER JOIN carriers ca ON ca.carrier_id = s.carrier_id
CROSS JOIN (SELECT AVG(DATEDIFF(delivered_date, promised_date)) AS overall_avg
            FROM   shipments WHERE delivered_date IS NOT NULL) o
WHERE  s.delivered_date IS NOT NULL
GROUP  BY ca.carrier_name, o.overall_avg
HAVING AVG(DATEDIFF(s.delivered_date, s.promised_date)) > o.overall_avg;

SELECT h.hub_id, h.hub_name, MAX(s.cost) AS second_highest_cost
FROM   shipments s
INNER JOIN hubs h ON h.hub_id = s.origin_hub_id
WHERE  s.cost < (SELECT MAX(x.cost)
                 FROM   shipments x
                 WHERE  x.origin_hub_id = s.origin_hub_id)
GROUP  BY h.hub_id, h.hub_name
ORDER  BY h.hub_id;

USE LogisticsDB;
GO

-- ===== Task 1: Joins =====

-- Q1. Shipments delayed by more than two days, with carrier names (INNER JOIN)
SELECT s.ShipmentID, c.CarrierName, s.PromisedDate, s.DeliveredDate,
       DATEDIFF(DAY, s.PromisedDate, COALESCE(s.DeliveredDate, GETDATE())) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c ON c.CarrierID = s.CarrierID
WHERE DATEDIFF(DAY, s.PromisedDate, COALESCE(s.DeliveredDate, GETDATE())) > 2
ORDER BY DelayDays DESC;

-- Q2. Hubs with no outbound shipments (LEFT JOIN)
SELECT h.HubName
FROM Hubs h
LEFT JOIN Shipments s ON s.OriginHubID = h.HubID
WHERE s.ShipmentID IS NULL;

-- Q3. Employees with their supervisors (Self join (LEFT))
SELECT e.EmployeeName, m.EmployeeName AS Supervisor
FROM Employees e
LEFT JOIN Employees m ON m.EmployeeID = e.SupervisorID
ORDER BY e.EmployeeID;

-- Q4. Customers who have never shipped (LEFT JOIN)
SELECT c.CustomerName
FROM Customers c
LEFT JOIN Shipments s ON s.CustomerID = c.CustomerID
WHERE s.ShipmentID IS NULL;

-- Q5. Carriers without shipments and shipments without a carrier (FULL JOIN)
SELECT c.CarrierName, s.ShipmentID
FROM Carriers c
FULL JOIN Shipments s ON s.CarrierID = c.CarrierID
WHERE c.CarrierID IS NULL OR s.ShipmentID IS NULL;

-- Q6. Origin and destination of every shipment (INNER JOIN (two joins to Hubs))
SELECT s.ShipmentID, o.HubName AS Origin, d.HubName AS Destination
FROM Shipments s
INNER JOIN Hubs o ON o.HubID = s.OriginHubID
INNER JOIN Hubs d ON d.HubID = s.DestHubID
ORDER BY s.ShipmentID;

-- Q7. Shipment count and total cost per carrier (LEFT JOIN)
SELECT c.CarrierName, COUNT(s.ShipmentID) AS Shipments,
       COALESCE(SUM(s.ShippingCost), 0) AS TotalCost
FROM Carriers c
LEFT JOIN Shipments s ON s.CarrierID = c.CarrierID
GROUP BY c.CarrierName
ORDER BY TotalCost DESC;

-- Q8. Pairs of customers in the same city (Self join (INNER))
SELECT a.CustomerName AS Customer1, b.CustomerName AS Customer2, a.City
FROM Customers a
INNER JOIN Customers b ON b.City = a.City AND b.CustomerID > a.CustomerID;

-- Q9. Tracking history of undelivered shipments (INNER JOIN)
SELECT s.ShipmentID, e.EventType, e.EventTime
FROM Shipments s
INNER JOIN DeliveryEvents e ON e.ShipmentID = s.ShipmentID
WHERE s.DeliveredDate IS NULL
ORDER BY s.ShipmentID, e.EventTime;

-- Q10. Outbound and inbound shipment counts per hub (FULL JOIN)
WITH Outb AS (
    SELECT OriginHubID AS HubID, COUNT(*) AS Outbound FROM Shipments GROUP BY OriginHubID
),
Inb AS (
    SELECT DestHubID AS HubID, COUNT(*) AS Inbound FROM Shipments GROUP BY DestHubID
)
SELECT h.HubName, COALESCE(o.Outbound, 0) AS Outbound, COALESCE(i.Inbound, 0) AS Inbound
FROM Outb o
FULL JOIN Inb i ON i.HubID = o.HubID
INNER JOIN Hubs h ON h.HubID = COALESCE(o.HubID, i.HubID)
ORDER BY h.HubID;

-- Task 2: Subqueries 

-- S1. Customers who shipped to every hub (NOT EXISTS)
SELECT c.CustomerName
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1 FROM Hubs h
    WHERE NOT EXISTS (
        SELECT 1 FROM Shipments s
        WHERE s.CustomerID = c.CustomerID AND s.DestHubID = h.HubID));

-- S2. Carriers whose average delay is above the overall average
SELECT c.CarrierName
FROM Carriers c
WHERE c.CarrierID IN (
    SELECT CarrierID FROM Shipments
    WHERE DeliveredDate IS NOT NULL
    GROUP BY CarrierID
    HAVING AVG(CASE WHEN DATEDIFF(DAY, PromisedDate, DeliveredDate) > 0
                THEN DATEDIFF(DAY, PromisedDate, DeliveredDate) ELSE 0 END * 1.0) >
        (SELECT AVG(CASE WHEN DATEDIFF(DAY, PromisedDate, DeliveredDate) > 0
                THEN DATEDIFF(DAY, PromisedDate, DeliveredDate) ELSE 0 END * 1.0)
         FROM Shipments WHERE DeliveredDate IS NOT NULL));

-- S3. Customers who have used SwiftCargo (IN)
SELECT CustomerName
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID FROM Shipments
    WHERE CarrierID = (SELECT CarrierID FROM Carriers WHERE CarrierName = 'SwiftCargo'));

-- S4. Hubs that have a pending outbound shipment (EXISTS)
SELECT h.HubName
FROM Hubs h
WHERE EXISTS (
    SELECT 1 FROM Shipments s
    WHERE s.OriginHubID = h.HubID AND s.DeliveredDate IS NULL);

-- S5. Shipments costlier than at least one GreenRoute shipment (ANY)
SELECT ShipmentID, ShippingCost
FROM Shipments
WHERE ShippingCost > ANY (
    SELECT ShippingCost FROM Shipments WHERE CarrierID = 3);

-- S6. Shipments costlier than every GreenRoute shipment (ALL)
SELECT ShipmentID, ShippingCost
FROM Shipments
WHERE ShippingCost > ALL (
    SELECT ShippingCost FROM Shipments WHERE CarrierID = 3);

-- Task 3: Subqueries rewritten as joins =====

-- Rewrite of the IN query
SELECT DISTINCT cu.CustomerName
FROM Customers cu
INNER JOIN Shipments s ON s.CustomerID = cu.CustomerID
INNER JOIN Carriers c ON c.CarrierID = s.CarrierID
WHERE c.CarrierName = 'SwiftCargo';

-- Rewrite of the EXISTS query
SELECT DISTINCT h.HubName
FROM Hubs h
INNER JOIN Shipments s ON s.OriginHubID = h.HubID
WHERE s.DeliveredDate IS NULL;

--  Task 4: Second-highest shipping cost per origin hub =====
SELECT DISTINCT h.HubName, s.ShippingCost AS SecondHighestCost
FROM Shipments s
INNER JOIN Hubs h ON h.HubID = s.OriginHubID
WHERE s.ShippingCost = (
    SELECT MAX(x.ShippingCost) FROM Shipments x
    WHERE x.OriginHubID = s.OriginHubID
      AND x.ShippingCost < (
          SELECT MAX(y.ShippingCost) FROM Shipments y
          WHERE y.OriginHubID = s.OriginHubID));

USE TelecomDB;
GO

-- Reporting date is fixed so results match the output document
DECLARE @Today DATE = '2026-12-25';

-- Q1. Total call minutes per plan
-- Purpose: Shows which plans generate the most voice traffic.
SELECT pl.PlanName, COALESCE(SUM(cr.Minutes), 0) AS TotalMinutes
FROM Plans pl
LEFT JOIN Subscribers s ON s.PlanID = pl.PlanID
LEFT JOIN CallRecords cr ON cr.SubscriberID = s.SubscriberID
GROUP BY pl.PlanName
ORDER BY TotalMinutes DESC;

-- Q2. Subscribers exceeding their data limit
-- Purpose: Finds subscribers who used more than their monthly limit in December 2026.
SELECT s.FullName, pl.PlanName, pl.DataLimitGB, SUM(cr.DataGB) AS UsedGB
FROM Subscribers s
JOIN Plans pl ON pl.PlanID = s.PlanID
JOIN CallRecords cr ON cr.SubscriberID = s.SubscriberID
WHERE cr.UsageDate >= '2026-12-01' AND cr.UsageDate < '2027-01-01'
GROUP BY s.SubscriberID, s.FullName, pl.PlanName, pl.DataLimitGB
HAVING SUM(cr.DataGB) > pl.DataLimitGB
ORDER BY UsedGB DESC;

-- Q3. Month-wise revenue
-- Purpose: Tracks the amount billed each month.
SELECT CONVERT(CHAR(7), InvoiceDate, 120) AS BillMonth, SUM(Amount) AS Revenue
FROM Invoices
GROUP BY CONVERT(CHAR(7), InvoiceDate, 120)
ORDER BY BillMonth;

-- Q4. Invoices overdue by more than 15 days
-- Purpose: Lists unpaid invoices that need follow-up.
SELECT i.InvoiceID, s.FullName, i.Amount, i.DueDate,
       DATEDIFF(DAY, i.DueDate, @Today) AS DaysOverdue
FROM Invoices i
JOIN Subscribers s ON s.SubscriberID = i.SubscriberID
WHERE i.PaidOn IS NULL AND DATEDIFF(DAY, i.DueDate, @Today) > 15
ORDER BY DaysOverdue DESC, i.InvoiceID;

-- Q5. Subscribers with no usage
-- Purpose: Identifies inactive connections.
SELECT s.SubscriberID, s.FullName, s.Circle
FROM Subscribers s
WHERE NOT EXISTS (SELECT 1 FROM CallRecords cr WHERE cr.SubscriberID = s.SubscriberID)
ORDER BY s.SubscriberID;

-- Q6. ARPU by circle
-- Purpose: Compares average revenue per user across circles for November 2026.
SELECT s.Circle,
       CAST(SUM(i.Amount) / COUNT(DISTINCT s.SubscriberID) AS DECIMAL(10,2)) AS ARPU
FROM Subscribers s
JOIN Invoices i ON i.SubscriberID = s.SubscriberID
WHERE i.InvoiceDate >= '2026-11-01' AND i.InvoiceDate < '2026-12-01'
GROUP BY s.Circle
ORDER BY ARPU DESC;

-- Q7. Plan popularity
-- Purpose: Ranks plans by number of subscribers.
SELECT pl.PlanName, COUNT(s.SubscriberID) AS Subscribers
FROM Plans pl
LEFT JOIN Subscribers s ON s.PlanID = pl.PlanID
GROUP BY pl.PlanName
ORDER BY Subscribers DESC, pl.PlanName;

-- Q8. Top 10 data consumers
-- Purpose: Finds the heaviest data users over November and December.
SELECT TOP 10 s.FullName, SUM(cr.DataGB) AS TotalGB
FROM Subscribers s
JOIN CallRecords cr ON cr.SubscriberID = s.SubscriberID
GROUP BY s.SubscriberID, s.FullName
ORDER BY TotalGB DESC;

-- Q9. Invoice number format and due-date status (Task 2)
-- Purpose: Formats invoice numbers and classifies each invoice, shown for subscribers 1 to 4.
SELECT CONCAT('INV-', CONVERT(CHAR(6), InvoiceDate, 112), '-',
              RIGHT(CONCAT('0000', InvoiceID), 4)) AS InvoiceNo,
       DueDate,
       CASE WHEN PaidOn IS NOT NULL AND PaidOn <= DueDate THEN 'Paid on time'
            WHEN PaidOn IS NOT NULL THEN 'Paid late'
            WHEN DueDate < @Today THEN 'Overdue'
            ELSE 'Not yet due' END AS DueStatus
FROM Invoices
WHERE SubscriberID <= 4
ORDER BY InvoiceID;

-- Q10. Effect of NULL on SUM and AVG (Task 3)
-- Purpose: SUM and AVG skip NULL values, so AVG divides by 12 subscribers instead of 14 unless NULL is replaced with 0.
WITH DecUsage AS (
    SELECT SubscriberID, SUM(DataGB) AS DataGB
    FROM CallRecords
    WHERE UsageDate >= '2026-12-01' AND UsageDate < '2027-01-01'
    GROUP BY SubscriberID
)
SELECT COUNT(*) AS AllSubscribers,
       COUNT(u.DataGB) AS WithUsage,
       SUM(u.DataGB) AS TotalGB,
       CAST(AVG(u.DataGB) AS DECIMAL(8,2)) AS AvgIgnoringNull,
       CAST(AVG(COALESCE(u.DataGB, 0)) AS DECIMAL(8,2)) AS AvgNullAsZero
FROM Subscribers s
LEFT JOIN DecUsage u ON u.SubscriberID = s.SubscriberID;

-- Q11. SUM when every value is missing (Task 3)
-- Purpose: For a subscriber with no usage rows, SUM returns NULL, not 0.
SELECT SUM(DataGB) AS RawSum, COALESCE(SUM(DataGB), 0) AS SumAsZero
FROM CallRecords
WHERE SubscriberID = 13;

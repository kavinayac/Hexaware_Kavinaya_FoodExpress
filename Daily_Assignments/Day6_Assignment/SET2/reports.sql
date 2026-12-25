USE InsuranceDB;
GO

-- Reporting date is fixed so results match the expected-result document
DECLARE @Today DATE = '2026-12-25';

-- Q1. Policies expiring in the next 30 days
SELECT p.PolicyNumber, c.FullName, p.EndDate,
       DATEDIFF(DAY, @Today, p.EndDate) AS DaysLeft
FROM Policy p
JOIN Customer c ON c.CustomerID = p.CustomerID
WHERE p.Status = 'Active'
  AND p.EndDate BETWEEN @Today AND DATEADD(DAY, 30, @Today)
ORDER BY p.EndDate;

-- Q2. Premium collected per product
SELECT pr.ProductName, SUM(pm.Amount) AS TotalPremium
FROM Product pr
JOIN Policy p ON p.ProductID = pr.ProductID
JOIN Premium pm ON pm.PolicyID = p.PolicyID
GROUP BY pr.ProductName
ORDER BY TotalPremium DESC;

-- Q3. Customers with more than one active policy
SELECT c.FullName, COUNT(*) AS ActivePolicies
FROM Customer c
JOIN Policy p ON p.CustomerID = c.CustomerID
WHERE p.Status = 'Active'
GROUP BY c.CustomerID, c.FullName
HAVING COUNT(*) > 1
ORDER BY c.FullName;

-- Q4. Claim ratio per product
WITH Prem AS (
    SELECT p.ProductID, SUM(pm.Amount) AS TotalPremium
    FROM Policy p JOIN Premium pm ON pm.PolicyID = p.PolicyID
    GROUP BY p.ProductID
),
Clm AS (
    SELECT p.ProductID, SUM(cl.ClaimAmount) AS TotalClaims
    FROM Policy p JOIN Claim cl ON cl.PolicyID = p.PolicyID
    WHERE cl.Status IN ('Approved', 'Settled')
    GROUP BY p.ProductID
)
SELECT pr.ProductName, Prem.TotalPremium,
       COALESCE(Clm.TotalClaims, 0) AS TotalClaims,
       CAST(COALESCE(Clm.TotalClaims, 0) * 100.0 / Prem.TotalPremium AS DECIMAL(6,2)) AS ClaimRatioPct
FROM Product pr
JOIN Prem ON Prem.ProductID = pr.ProductID
LEFT JOIN Clm ON Clm.ProductID = pr.ProductID
ORDER BY ClaimRatioPct DESC;

-- Q5. Policies without claims
SELECT p.PolicyNumber, p.Status
FROM Policy p
WHERE NOT EXISTS (SELECT 1 FROM Claim cl WHERE cl.PolicyID = p.PolicyID)
ORDER BY p.PolicyNumber;

-- Q6. Average premium by age band
WITH PolicyPremium AS (
    SELECT PolicyID, SUM(Amount) AS Total FROM Premium GROUP BY PolicyID
),
Aged AS (
    SELECT CustomerID,
           DATEDIFF(YEAR, DateOfBirth, @Today)
           - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, DateOfBirth, @Today), DateOfBirth) > @Today
                  THEN 1 ELSE 0 END AS Age
    FROM Customer
),
Banded AS (
    SELECT CASE WHEN Age < 30 THEN 'Under 30'
                WHEN Age < 45 THEN '30-44'
                WHEN Age < 60 THEN '45-59'
                ELSE '60 and above' END AS AgeBand, pp.Total
    FROM Aged a
    JOIN Policy p ON p.CustomerID = a.CustomerID
    JOIN PolicyPremium pp ON pp.PolicyID = p.PolicyID
)
SELECT AgeBand, COUNT(*) AS Policies,
       CAST(AVG(Total) AS DECIMAL(12,2)) AS AvgPremiumPerPolicy
FROM Banded
GROUP BY AgeBand
ORDER BY AvgPremiumPerPolicy;

-- Q7. Monthly new policies
SELECT CONVERT(CHAR(7), StartDate, 120) AS StartMonth, COUNT(*) AS NewPolicies
FROM Policy
WHERE StartDate >= '2026-01-01'
GROUP BY CONVERT(CHAR(7), StartDate, 120)
ORDER BY StartMonth;

-- Q8. Top 5 agents by premium
SELECT TOP 5 a.AgentName, SUM(pm.Amount) AS TotalPremium
FROM Agent a
JOIN Policy p ON p.AgentID = a.AgentID
JOIN Premium pm ON pm.PolicyID = p.PolicyID
GROUP BY a.AgentID, a.AgentName
ORDER BY TotalPremium DESC;

-- Q9. Policy age bands and masked policy numbers (Task 2)
SELECT CONCAT(LEFT(PolicyNumber, 4), '****-', RIGHT(PolicyNumber, 4)) AS MaskedPolicyNumber,
       DATEDIFF(DAY, StartDate, @Today) AS AgeInDays,
       CASE WHEN DATEADD(YEAR, 1, StartDate) > @Today THEN 'Under 1 year'
            WHEN DATEADD(YEAR, 3, StartDate) > @Today THEN '1 to 3 years'
            ELSE '3 years and above' END AS PolicyAgeBand
FROM Policy
ORDER BY PolicyID;

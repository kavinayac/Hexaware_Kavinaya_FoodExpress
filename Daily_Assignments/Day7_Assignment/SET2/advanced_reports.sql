USE LoanDB;
GO

-- ===== Task 1 =====

-- Q1. Loans overdue by more than three instalments (INNER JOIN)
SELECT l.LoanID, c.CustomerName, COUNT(*) AS OverdueInstalments, SUM(r.Amount) AS OverdueAmount
FROM Loans l
INNER JOIN Customers c ON c.CustomerID = l.CustomerID
INNER JOIN Repayments r ON r.LoanID = l.LoanID
WHERE r.PaidDate IS NULL AND r.DueDate < CAST(GETDATE() AS DATE)
GROUP BY l.LoanID, c.CustomerName
HAVING COUNT(*) > 3
ORDER BY OverdueInstalments DESC, l.LoanID;

-- Q2. Customers with loans in more than one branch (INNER JOIN)
SELECT c.CustomerName, COUNT(DISTINCT l.BranchID) AS Branches
FROM Customers c
INNER JOIN Loans l ON l.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT l.BranchID) > 1;

-- Q3. Guarantors who are also borrowers (Self join on Loans)
SELECT DISTINCT c.CustomerName AS GuarantorAndBorrower
FROM Loans g
INNER JOIN Loans b ON b.CustomerID = g.GuarantorID
INNER JOIN Customers c ON c.CustomerID = g.GuarantorID
ORDER BY c.CustomerName;

-- Q4. Branches with no loans (LEFT JOIN)
SELECT b.BranchName
FROM Branches b
LEFT JOIN Loans l ON l.BranchID = b.BranchID
WHERE l.LoanID IS NULL;

-- Q5. Customers with no loan (LEFT JOIN)
SELECT c.CustomerName
FROM Customers c
LEFT JOIN Loans l ON l.CustomerID = c.CustomerID
WHERE l.LoanID IS NULL;

-- Q6. Every loan with borrower and guarantor names (INNER and LEFT JOIN)
SELECT l.LoanID, c.CustomerName AS Borrower, g.CustomerName AS Guarantor, l.Principal
FROM Loans l
INNER JOIN Customers c ON c.CustomerID = l.CustomerID
LEFT JOIN Customers g ON g.CustomerID = l.GuarantorID
ORDER BY l.LoanID;

-- Q7. Loan count and total principal per branch (LEFT JOIN)
SELECT b.BranchName, COUNT(l.LoanID) AS Loans, COALESCE(SUM(l.Principal), 0) AS TotalPrincipal
FROM Branches b
LEFT JOIN Loans l ON l.BranchID = b.BranchID
GROUP BY b.BranchName
ORDER BY TotalPrincipal DESC;

-- Q8. Customers guaranteeing more than one loan (INNER JOIN)
SELECT c.CustomerName, COUNT(*) AS LoansGuaranteed
FROM Customers c
INNER JOIN Loans l ON l.GuarantorID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(*) > 1;

-- Q9. Amount repaid against each loan (LEFT JOIN)
SELECT l.LoanID, l.Principal, COALESCE(SUM(r.Amount), 0) AS Repaid
FROM Loans l
LEFT JOIN Repayments r ON r.LoanID = l.LoanID AND r.PaidDate IS NOT NULL
GROUP BY l.LoanID, l.Principal
ORDER BY l.LoanID;

-- Q10. Borrowing and guarantee role of each customer (FULL JOIN)
WITH Borrowers AS (SELECT DISTINCT CustomerID FROM Loans),
Guarantors AS (SELECT DISTINCT GuarantorID AS CustomerID FROM Loans WHERE GuarantorID IS NOT NULL)
SELECT c.CustomerName,
       CASE WHEN b.CustomerID IS NULL THEN 'Guarantor only'
            WHEN g.CustomerID IS NULL THEN 'Borrower only'
            ELSE 'Both' END AS LoanRole
FROM Borrowers b
FULL JOIN Guarantors g ON g.CustomerID = b.CustomerID
INNER JOIN Customers c ON c.CustomerID = COALESCE(b.CustomerID, g.CustomerID)
ORDER BY c.CustomerName;

-- Task 2A. Correlated subquery
WITH Exposure AS (
    SELECT BranchID, CustomerID, SUM(Principal) AS Total
    FROM Loans
    GROUP BY BranchID, CustomerID
)
SELECT c.CustomerName, b.BranchName, e.Total
FROM Exposure e
INNER JOIN Customers c ON c.CustomerID = e.CustomerID
INNER JOIN Branches b ON b.BranchID = e.BranchID
WHERE e.Total > (SELECT AVG(x.Total) FROM Exposure x WHERE x.BranchID = e.BranchID)
ORDER BY b.BranchName, c.CustomerName;

-- Task 2B. Uncorrelated subquery
WITH Exposure AS (
    SELECT BranchID, CustomerID, SUM(Principal) AS Total
    FROM Loans
    GROUP BY BranchID, CustomerID
)
SELECT c.CustomerName, b.BranchName, e.Total
FROM Exposure e
INNER JOIN (SELECT BranchID, AVG(Total) AS AvgTotal
            FROM Exposure
            GROUP BY BranchID) a ON a.BranchID = e.BranchID
INNER JOIN Customers c ON c.CustomerID = e.CustomerID
INNER JOIN Branches b ON b.BranchID = e.BranchID
WHERE e.Total > a.AvgTotal
ORDER BY b.BranchName, c.CustomerName;

-- Task 3. Customers with a loan but no repayment in the last 60 days
SELECT c.CustomerName
FROM Customers c
WHERE EXISTS (SELECT 1 FROM Loans l WHERE l.CustomerID = c.CustomerID)
  AND NOT EXISTS (
      SELECT 1
      FROM Loans l
      INNER JOIN Repayments r ON r.LoanID = l.LoanID
      WHERE l.CustomerID = c.CustomerID
        AND r.PaidDate >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE)));

-- Task 4. Branches whose highest loan exceeds the average of branch maximums
SELECT b.BranchName, MAX(l.Principal) AS HighestLoan
FROM Branches b
INNER JOIN Loans l ON l.BranchID = b.BranchID
GROUP BY b.BranchName
HAVING MAX(l.Principal) > (
    SELECT AVG(m.MaxLoan)
    FROM (SELECT MAX(Principal) AS MaxLoan
          FROM Loans
          GROUP BY BranchID) m);

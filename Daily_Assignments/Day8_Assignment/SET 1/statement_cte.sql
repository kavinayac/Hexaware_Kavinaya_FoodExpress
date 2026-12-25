-- Day 8, Task 4: monthly statement (run transfer.sql first)
USE BankDay8DB;
GO
-- Old version: a correlated subquery recalculates the balance for every row
SELECT t.account_id, t.txn_id, t.txn_date, t.description, t.amount,
       (SELECT SUM(x.amount) FROM dbo.AccountTxn x
        WHERE x.account_id = t.account_id AND x.txn_id <= t.txn_id) AS balance
FROM dbo.AccountTxn t
WHERE t.account_id = 101
ORDER BY t.txn_id;

-- New version: CTE with ROW_NUMBER and LAG
DECLARE @month DATE = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);

WITH Running AS (
    SELECT account_id, txn_id, txn_date, description, amount,
           SUM(amount) OVER (PARTITION BY account_id ORDER BY txn_id
                             ROWS UNBOUNDED PRECEDING) AS balance
    FROM dbo.AccountTxn
),
WithPrevious AS (
    SELECT *, LAG(balance, 1, 0) OVER (PARTITION BY account_id ORDER BY txn_id) AS previous_balance
    FROM Running
)
SELECT account_id,
       ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_id) AS line_no,
       txn_date, description, previous_balance, amount, balance
FROM WithPrevious
WHERE txn_date >= @month AND txn_date < DATEADD(MONTH, 1, @month)
ORDER BY account_id, line_no;
GO

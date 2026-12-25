USE BankDay10;
GO
PRINT 'Test 1: transaction audit (expect 2 INSERT, 1 UPDATE, 1 DELETE)';
INSERT dbo.account_transaction (account_id, txn_type, amount)
VALUES (1,'Deposit',500), (2,'Withdraw',200);
UPDATE dbo.account_transaction SET amount = 600 WHERE txn_id = 1;
DELETE dbo.account_transaction WHERE txn_id = 2;
SELECT * FROM dbo.transaction_audit ORDER BY audit_id;
GO
PRINT 'Test 2: batch of five, account 4 would go negative (whole batch rejected)';
SELECT account_id, account_type, balance AS before_balance FROM dbo.accounts;
BEGIN TRY
    UPDATE dbo.vw_accounts SET balance = balance - 1000 WHERE account_id BETWEEN 1 AND 5;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
SELECT account_id, account_type, balance AS after_balance FROM dbo.accounts;  -- unchanged
GO
PRINT 'Test 3: valid batch without account 4 (current account 3 may go negative)';
UPDATE dbo.vw_accounts SET balance = balance - 1000 WHERE account_id IN (1,2,3,5);
SELECT * FROM dbo.accounts;
SELECT * FROM dbo.balance_audit ORDER BY audit_id;   -- 4 rows
GO
-- Test 4: recursive triggers
DROP TABLE IF EXISTS dbo.trg_demo;
CREATE TABLE dbo.trg_demo (id INT PRIMARY KEY, hits INT NOT NULL);
INSERT dbo.trg_demo VALUES (1, 0);
GO
CREATE TRIGGER dbo.trg_demo_update ON dbo.trg_demo AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE t SET hits = t.hits + 1
    FROM dbo.trg_demo t JOIN inserted i ON i.id = t.id;
END;
GO
ALTER DATABASE CURRENT SET RECURSIVE_TRIGGERS ON;
GO
PRINT 'Test 4a: no guard, the trigger calls itself until the 32-level limit';
BEGIN TRY
    UPDATE dbo.trg_demo SET hits = 0 WHERE id = 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO
ALTER TRIGGER dbo.trg_demo_update ON dbo.trg_demo AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;   -- loop guard
    UPDATE t SET hits = t.hits + 1
    FROM dbo.trg_demo t JOIN inserted i ON i.id = t.id;
END;
GO
PRINT 'Test 4b: with the guard (expect hits = 1)';
UPDATE dbo.trg_demo SET hits = 0 WHERE id = 1;
SELECT * FROM dbo.trg_demo;
GO
ALTER DATABASE CURRENT SET RECURSIVE_TRIGGERS OFF;
GO
PRINT 'Test 4c: recursion switched off (expect hits = 1)';
UPDATE dbo.trg_demo SET hits = 0 WHERE id = 1;
SELECT * FROM dbo.trg_demo;
GO

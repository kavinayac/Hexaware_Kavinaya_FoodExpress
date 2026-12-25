-- Day 8, Set 1: Bank Funds Transfer (SQL Server 2025)
-- Run the whole file in SSMS (F5). Results are in the Results and Messages tabs.
IF DB_ID('BankDay8DB') IS NULL CREATE DATABASE BankDay8DB;
GO
USE BankDay8DB;
GO
DROP PROCEDURE IF EXISTS dbo.usp_TransferFunds;
DROP TABLE IF EXISTS dbo.AccountTxn;
DROP TABLE IF EXISTS dbo.Accounts;
GO
CREATE TABLE dbo.Accounts (
    account_id  INT PRIMARY KEY,
    holder_name VARCHAR(50)   NOT NULL,
    status      VARCHAR(10)   NOT NULL,
    balance     DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
);
CREATE TABLE dbo.AccountTxn (
    txn_id      INT IDENTITY(1,1) PRIMARY KEY,
    account_id  INT NOT NULL REFERENCES dbo.Accounts(account_id),
    txn_date    DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    description VARCHAR(50)   NOT NULL,
    amount      DECIMAL(12,2) NOT NULL   -- positive = credit, negative = debit
);
INSERT INTO dbo.Accounts VALUES
 (101,'Anitha','Active',50000), (102,'Bala','Active',20000),
 (103,'Charles','Frozen',5000), (999,'Bank Fee Account','Active',0);
INSERT INTO dbo.AccountTxn (account_id, description, amount) VALUES
 (101,'Opening balance',50000), (102,'Opening balance',20000), (103,'Opening balance',5000);
GO

-- Task 1: funds transfer with validation, TRY...CATCH and THROW
CREATE PROCEDURE dbo.usp_TransferFunds
    @from INT, @to INT, @amount DECIMAL(12,2),
    @fee DECIMAL(12,2) = 0,
    @fail_after_debit BIT = 0,   -- demo switch for Task 2
    @fail_fee BIT = 0            -- demo switch for Task 3
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT OFF;          -- keeps the transaction usable for the savepoint
    BEGIN TRY
        IF @amount IS NULL OR @amount <= 0 THROW 50001, 'Amount must be greater than zero.', 1;
        IF @from = @to THROW 50002, 'Source and target accounts must differ.', 1;

        BEGIN TRAN;

        DECLARE @balance DECIMAL(12,2), @from_status VARCHAR(10), @to_status VARCHAR(10);
        -- UPDLOCK stops another transfer from spending the same balance
        SELECT @balance = balance, @from_status = status
        FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK) WHERE account_id = @from;
        SELECT @to_status = status
        FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK) WHERE account_id = @to;

        IF @from_status IS NULL OR @to_status IS NULL THROW 50003, 'Account not found.', 1;
        IF @from_status <> 'Active' OR @to_status <> 'Active' THROW 50004, 'Account is not active.', 1;
        IF @balance < @amount THROW 50005, 'Insufficient balance.', 1;

        UPDATE dbo.Accounts SET balance = balance - @amount WHERE account_id = @from;
        INSERT INTO dbo.AccountTxn (account_id, description, amount) VALUES (@from, 'Transfer out', -@amount);

        IF @fail_after_debit = 1
        BEGIN
            SELECT 'Inside transaction, after debit' AS stage, account_id, balance
            FROM dbo.Accounts WHERE account_id IN (@from, @to);
            THROW 50010, 'Deliberate failure after debit.', 1;
        END;

        UPDATE dbo.Accounts SET balance = balance + @amount WHERE account_id = @to;
        INSERT INTO dbo.AccountTxn (account_id, description, amount) VALUES (@to, 'Transfer in', @amount);

        -- Task 3: the fee step can be undone on its own
        IF @fee > 0
        BEGIN
            SAVE TRAN FeeStep;
            BEGIN TRY
                UPDATE dbo.Accounts SET balance = balance - @fee WHERE account_id = @from;
                UPDATE dbo.Accounts SET balance = balance + @fee WHERE account_id = 999;
                INSERT INTO dbo.AccountTxn (account_id, description, amount)
                VALUES (@from, 'Transfer fee', -@fee), (999, 'Fee received', @fee);
                IF @fail_fee = 1 THROW 50020, 'Fee posting failed.', 1;
            END TRY
            BEGIN CATCH
                IF XACT_STATE() <> 1 THROW;    -- doomed: full rollback below
                ROLLBACK TRAN FeeStep;
                PRINT 'Fee rolled back to savepoint: ' + ERROR_MESSAGE();
            END CATCH;
        END;

        COMMIT TRAN;
        PRINT 'Transfer committed.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

SELECT 'Start' AS stage, account_id, holder_name, status, balance FROM dbo.Accounts;

-- Test 1: successful transfer
EXEC dbo.usp_TransferFunds @from = 101, @to = 102, @amount = 10000;
SELECT 'After successful transfer' AS stage, account_id, balance FROM dbo.Accounts;

-- Test 2: insufficient balance
BEGIN TRY EXEC dbo.usp_TransferFunds @from = 102, @to = 101, @amount = 100000; END TRY
BEGIN CATCH PRINT CONCAT('Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE()); END CATCH;

-- Test 3: frozen account
BEGIN TRY EXEC dbo.usp_TransferFunds @from = 101, @to = 103, @amount = 500; END TRY
BEGIN CATCH PRINT CONCAT('Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE()); END CATCH;

-- Task 2: deliberate failure after the debit (rollback evidence)
SELECT 'Before failure' AS stage, account_id, balance FROM dbo.Accounts WHERE account_id IN (101,102);
BEGIN TRY EXEC dbo.usp_TransferFunds @from = 101, @to = 102, @amount = 5000, @fail_after_debit = 1; END TRY
BEGIN CATCH PRINT CONCAT('Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE()); END CATCH;
SELECT 'After rollback' AS stage, account_id, balance FROM dbo.Accounts WHERE account_id IN (101,102);

-- Task 3: fee fails, transfer is kept
EXEC dbo.usp_TransferFunds @from = 101, @to = 102, @amount = 2000, @fee = 50, @fail_fee = 1;
SELECT 'Fee rolled back' AS stage, account_id, balance FROM dbo.Accounts WHERE account_id IN (101,102,999);

-- Transfer with a successful fee
EXEC dbo.usp_TransferFunds @from = 101, @to = 102, @amount = 1000, @fee = 25;
SELECT 'Final' AS stage, account_id, balance FROM dbo.Accounts;
GO

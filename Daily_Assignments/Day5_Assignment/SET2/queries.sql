USE BankBranchDB;
GO

-- INSERT
INSERT INTO Account (AccountNumber, AccountType, Balance, CustomerID, ManagerID)
VALUES ('1000000013', 'Savings', 25000, 3, 3);
SELECT * FROM Account WHERE AccountNumber = '1000000013';

-- UPDATE (before and after)
UPDATE Account SET Balance = Balance + 5000 WHERE AccountNumber = '1000000013';
SELECT * FROM Account WHERE AccountNumber = '1000000013';

-- DELETE zero-balance account (its LastTransaction row goes by cascade)
SELECT * FROM Account WHERE AccountNumber = '1000000010';
DELETE FROM Account WHERE AccountNumber = '1000000010' AND Balance = 0;
SELECT * FROM Account WHERE AccountNumber = '1000000010';
GO

-- Opened in the last calendar quarter with balance above a threshold
DECLARE @Start DATE = DATEADD(QUARTER, DATEDIFF(QUARTER, 0, GETDATE()) - 1, 0);
DECLARE @End DATE = DATEADD(DAY, -1, DATEADD(QUARTER, 1, @Start));
DECLARE @Threshold DECIMAL(14,2) = 50000;

SELECT * FROM Account
WHERE OpenedOn BETWEEN @Start AND @End AND Balance > @Threshold;

-- IN, AND, OR
SELECT * FROM Account
WHERE AccountType IN ('Savings', 'Salary')
  AND (Balance > 90000 OR OpenedOn BETWEEN @Start AND @End);
GO

-- Failing test: negative savings balance breaks CK_Account_Savings
BEGIN TRY
    UPDATE Account SET Balance = -100 WHERE AccountNumber = '1000000001';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

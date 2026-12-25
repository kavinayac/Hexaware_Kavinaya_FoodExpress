USE HospitalDB;
GO

-- 1. ADD COLUMN: existing rows get NULL
ALTER TABLE Patient ADD insurance_id VARCHAR(30) NULL;
GO
SELECT PatientID, FullName, insurance_id FROM Patient;
GO

-- 2. RENAME TABLE (SQL Server uses sp_rename, not ALTER TABLE)
EXEC sp_rename 'Billing', 'Invoice';
GO
SELECT * FROM Invoice;
GO

-- 3. DROP CONSTRAINT: negative amounts are now accepted
ALTER TABLE Invoice DROP CONSTRAINT CK_Billing_Amount;
GO
BEGIN TRAN;
    UPDATE Invoice SET BillAmount = -1 WHERE BillID = 1;
    SELECT * FROM Invoice WHERE BillID = 1;
ROLLBACK;
GO

-- Put the rule back so bills stay non-negative
ALTER TABLE Invoice ADD CONSTRAINT CK_Billing_Amount CHECK (BillAmount >= 0);
GO

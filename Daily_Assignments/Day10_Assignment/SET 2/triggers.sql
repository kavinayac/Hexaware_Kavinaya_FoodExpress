USE BankDay10;
GO
CREATE OR ALTER TRIGGER dbo.trg_transaction_audit
ON dbo.account_transaction
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.transaction_audit (txn_id, action, old_amount, new_amount, changed_by, changed_at)
    SELECT COALESCE(i.txn_id, d.txn_id),
           CASE WHEN d.txn_id IS NULL THEN 'INSERT'
                WHEN i.txn_id IS NULL THEN 'DELETE'
                ELSE 'UPDATE' END,
           d.amount, i.amount, ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.txn_id = i.txn_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_balance_audit
ON dbo.accounts
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.balance_audit (account_id, old_balance, new_balance, changed_by, changed_at)
    SELECT i.account_id, d.balance, i.balance, ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted i
    JOIN deleted d ON d.account_id = i.account_id
    WHERE i.balance <> d.balance;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_vw_accounts_guard
ON dbo.vw_accounts
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(account_id)
        THROW 50001, 'account_id cannot be updated.', 1;

    IF EXISTS (SELECT 1 FROM inserted WHERE account_type = 'Savings' AND balance < 0)
        THROW 50002, 'Savings balance cannot be negative. No rows were updated.', 1;

    UPDATE a
    SET customer_name = i.customer_name, account_type = i.account_type, balance = i.balance
    FROM dbo.accounts a
    JOIN inserted i ON i.account_id = a.account_id;
END;
GO

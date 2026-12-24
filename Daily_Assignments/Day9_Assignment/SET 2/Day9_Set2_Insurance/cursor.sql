USE InsuranceDay9;
GO
CREATE OR ALTER PROCEDURE dbo.usp_LapsePolicies_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @id INT;
    BEGIN TRANSACTION;
    DECLARE cur CURSOR LOCAL FORWARD_ONLY STATIC FOR
        SELECT policy_id FROM dbo.Policies
        WHERE status = 'Active' AND premium_paid = 0
          AND premium_due_date < CAST(GETDATE() AS DATE);
    OPEN cur;
    FETCH NEXT FROM cur INTO @id;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Policies SET status = 'Lapsed' WHERE policy_id = @id;
        INSERT dbo.PolicyAudit (policy_id, action, old_status, new_status)
        VALUES (@id, 'Lapse', 'Active', 'Lapsed');
        FETCH NEXT FROM cur INTO @id;
    END;
    CLOSE cur;
    DEALLOCATE cur;
    COMMIT TRANSACTION;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_LapsePolicies_SetBased
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Policies
    SET status = 'Lapsed'
    OUTPUT inserted.policy_id, 'Lapse', deleted.status, inserted.status
    INTO dbo.PolicyAudit (policy_id, action, old_status, new_status)
    WHERE status = 'Active' AND premium_paid = 0
      AND premium_due_date < CAST(GETDATE() AS DATE);
END;
GO
BEGIN TRANSACTION;
EXEC dbo.usp_LapsePolicies_Cursor;
SELECT * FROM dbo.PolicyAudit WHERE action = 'Lapse';   
ROLLBACK TRANSACTION;
GO
EXEC dbo.usp_LapsePolicies_SetBased;
SELECT * FROM dbo.PolicyAudit WHERE action = 'Lapse';   
GO

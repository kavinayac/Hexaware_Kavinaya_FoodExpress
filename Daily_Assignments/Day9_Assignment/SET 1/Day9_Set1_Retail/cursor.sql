USE RetailDay9;
GO
-- Cursor version
CREATE OR ALTER PROCEDURE dbo.usp_FollowUp_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @order_id INT;
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT order_id FROM dbo.Orders
        WHERE status = 'Pending' AND order_date < DATEADD(DAY, -3, SYSDATETIME());
    OPEN cur;
    FETCH NEXT FROM cur INTO @order_id;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.OrderFollowUps WHERE order_id = @order_id)
            INSERT dbo.OrderFollowUps (order_id, note)
            VALUES (@order_id, N'Pending more than 3 days');
        FETCH NEXT FROM cur INTO @order_id;
    END;
    CLOSE cur;
    DEALLOCATE cur;
END;
GO
-- Set-based version
CREATE OR ALTER PROCEDURE dbo.usp_FollowUp_SetBased
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.OrderFollowUps (order_id, note)
    SELECT o.order_id, N'Pending more than 3 days'
    FROM dbo.Orders o
    WHERE o.status = 'Pending'
      AND o.order_date < DATEADD(DAY, -3, SYSDATETIME())
      AND NOT EXISTS (SELECT 1 FROM dbo.OrderFollowUps f WHERE f.order_id = o.order_id);
END;
GO
-- Test both from the same starting point (expect 2 rows each)
DELETE dbo.OrderFollowUps;
EXEC dbo.usp_FollowUp_Cursor;
SELECT order_id, note FROM dbo.OrderFollowUps;
DELETE dbo.OrderFollowUps;
EXEC dbo.usp_FollowUp_SetBased;
SELECT order_id, note FROM dbo.OrderFollowUps;
GO

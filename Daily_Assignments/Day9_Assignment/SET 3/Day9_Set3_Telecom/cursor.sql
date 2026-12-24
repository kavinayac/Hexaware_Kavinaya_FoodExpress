USE TelecomDay9;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Notify_Cursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT;
    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT subscriber_id FROM dbo.vw_prepaid_subscribers WHERE balance < 50;
    OPEN cur;
    FETCH NEXT FROM cur INTO @id;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT dbo.Notifications (subscriber_id, message)
        VALUES (@id, N'Your balance is below 50. Please recharge.');
        FETCH NEXT FROM cur INTO @id;
    END;
    CLOSE cur;
    DEALLOCATE cur;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Notify_SetBased
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.Notifications (subscriber_id, message)
    SELECT subscriber_id, N'Your balance is below 50. Please recharge.'
    FROM dbo.vw_prepaid_subscribers
    WHERE balance < 50;
END;
GO

SET NOCOUNT ON;
DECLARE @t TABLE (run_no INT, method VARCHAR(10), rows_inserted INT, ms DECIMAL(12,2));
DECLARE @i INT = 1, @start DATETIME2;
WHILE @i <= 3
BEGIN
    TRUNCATE TABLE dbo.Notifications;
    SET @start = SYSDATETIME();
    EXEC dbo.usp_Notify_Cursor;
    INSERT @t SELECT @i, 'Cursor', COUNT(*),
        DATEDIFF(MICROSECOND, @start, SYSDATETIME()) / 1000.0 FROM dbo.Notifications;

    TRUNCATE TABLE dbo.Notifications;
    SET @start = SYSDATETIME();
    EXEC dbo.usp_Notify_SetBased;
    INSERT @t SELECT @i, 'Set-based', COUNT(*),
        DATEDIFF(MICROSECOND, @start, SYSDATETIME()) / 1000.0 FROM dbo.Notifications;
    SET @i += 1;
END;
SELECT * FROM @t ORDER BY method, run_no;
SELECT method, MAX(rows_inserted) AS rows_inserted,
       CAST(AVG(ms) AS DECIMAL(12,2)) AS avg_ms
FROM @t GROUP BY method;
GO

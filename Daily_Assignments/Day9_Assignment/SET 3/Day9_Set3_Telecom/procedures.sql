USE TelecomDay9;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @subscriber_id INT,
    @plan_id INT,
    @amount DECIMAL(10,2),
    @new_balance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @new_balance = NULL;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @price DECIMAL(10,2), @days INT;
        SELECT @price = price, @days = validity_days
        FROM dbo.Plans WHERE plan_id = @plan_id AND is_active = 1;

        IF @price IS NULL
            THROW 50001, 'Plan not found or inactive.', 1;
        IF @amount IS NULL OR @amount <> @price
            THROW 50002, 'Amount must equal the plan price.', 1;

        DECLARE @today DATE = GETDATE();
        UPDATE dbo.Subscribers
        SET balance = balance + @amount,
            expiry_date = DATEADD(DAY, @days,
                CASE WHEN expiry_date > @today THEN expiry_date ELSE @today END),
            @new_balance = balance + @amount
        WHERE subscriber_id = @subscriber_id AND subscriber_type = 'Prepaid';

        IF @@ROWCOUNT = 0
            THROW 50003, 'Prepaid subscriber not found.', 1;

        INSERT dbo.Recharges (subscriber_id, plan_id, amount)
        VALUES (@subscriber_id, @plan_id, @amount);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @new_balance = NULL;
        THROW;
    END CATCH
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft (@subscriber_id INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT CASE WHEN expiry_date > CAST(GETDATE() AS DATE)
                        THEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), expiry_date)
                        ELSE 0 END
            FROM dbo.Subscribers WHERE subscriber_id = @subscriber_id);
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges (@subscriber_id INT)
RETURNS TABLE
AS
RETURN
    SELECT TOP (5) recharge_id, plan_id, amount, recharged_at
    FROM dbo.Recharges
    WHERE subscriber_id = @subscriber_id
    ORDER BY recharged_at DESC, recharge_id DESC;
GO
DECLARE @b DECIMAL(10,2);
EXEC dbo.usp_Recharge 1, 1, 199, @b OUTPUT;
SELECT @b AS new_balance;
GO
DECLARE @b DECIMAL(10,2);
BEGIN TRY
    EXEC dbo.usp_Recharge 1, 1, 10, @b OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO
SELECT dbo.fn_ValidityDaysLeft(1) AS days_left;
SELECT * FROM dbo.fn_LastFiveRecharges(1) ORDER BY recharged_at DESC;
GO

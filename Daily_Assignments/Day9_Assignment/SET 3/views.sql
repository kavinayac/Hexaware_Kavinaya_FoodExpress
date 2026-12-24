USE TelecomDay9;
GO
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers AS
SELECT subscriber_id, subscriber_name, subscriber_type, balance, expiry_date
FROM dbo.Subscribers
WHERE subscriber_type = 'Prepaid'
WITH CHECK OPTION;
GO
CREATE OR ALTER VIEW dbo.vw_recharge_summary AS
SELECT s.subscriber_id, s.subscriber_name,
       COUNT(r.recharge_id) AS recharge_count,
       COALESCE(SUM(r.amount), 0) AS total_amount,
       MAX(r.recharged_at) AS last_recharge
FROM dbo.vw_prepaid_subscribers s
LEFT JOIN dbo.Recharges r ON r.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name;
GO
SELECT TOP (10) * FROM dbo.vw_prepaid_subscribers ORDER BY subscriber_id;  -- 4 is hidden
SELECT TOP (10) * FROM dbo.vw_recharge_summary ORDER BY subscriber_id;


BEGIN TRY
    UPDATE dbo.vw_prepaid_subscribers SET subscriber_type = 'Postpaid' WHERE subscriber_id = 2;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO

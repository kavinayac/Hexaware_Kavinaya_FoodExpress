USE RetailDay10;
GO
PRINT 'Test 1: single-row update (expect 1 audit row)';
UPDATE dbo.product_price SET price = 400 WHERE product_id = 1;
SELECT * FROM dbo.price_audit ORDER BY audit_id;
GO
PRINT 'Test 2: multi-row update (expect 3 new audit rows, 4 in total)';
UPDATE dbo.product_price SET price = price * 1.10;
SELECT * FROM dbo.price_audit ORDER BY audit_id;
GO
PRINT 'Test 3: single row below cost (expect price unchanged, 1 rejected row)';
UPDATE dbo.product_price SET price = 50 WHERE product_id = 2;
SELECT * FROM dbo.product_price;
SELECT * FROM dbo.price_rejected;
GO
PRINT 'Test 4: mixed multi-row (product 1 changes; 2 and 3 are rejected)';
UPDATE dbo.product_price SET price = price - 50;
SELECT * FROM dbo.product_price;
SELECT * FROM dbo.price_audit ORDER BY audit_id;      -- 5 rows
SELECT * FROM dbo.price_rejected ORDER BY rejected_id; -- 3 rows
GO
PRINT 'Test 5: insert below cost (expect no product 4, 4 rejected rows)';
INSERT dbo.product_price VALUES (4, N'Sugar 1 kg', 40, 30);
SELECT * FROM dbo.product_price;
SELECT * FROM dbo.price_rejected ORDER BY rejected_id;
GO
PRINT 'Test 6: tampering with the audit table (expect an error)';
BEGIN TRY
    EXEC ('DELETE FROM dbo.price_audit');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO

USE RetailDay9;
GO
-- 1. Order summary: cost price and supplier columns are not exposed
CREATE OR ALTER VIEW dbo.vw_order_summary AS
SELECT o.order_id, o.order_no, o.order_date, o.status, c.customer_name,
       COUNT(*) AS line_count,
       SUM(l.quantity * l.unit_price) AS order_total
FROM dbo.Orders o
JOIN dbo.Customers c ON c.customer_id = o.customer_id
JOIN dbo.OrderLines l ON l.order_id = o.order_id
GROUP BY o.order_id, o.order_no, o.order_date, o.status, c.customer_name;
GO
-- 2. Low stock: single table, so it is updatable
CREATE OR ALTER VIEW dbo.vw_low_stock AS
SELECT product_id, product_name, stock_qty, reorder_level
FROM dbo.Products
WHERE stock_qty <= reorder_level
WITH CHECK OPTION;
GO
SELECT * FROM dbo.vw_order_summary;
SELECT * FROM dbo.vw_low_stock;

UPDATE dbo.vw_low_stock SET stock_qty = 6 WHERE product_id = 3;

-- Rejected (error 550): the row would leave the view
BEGIN TRY
    UPDATE dbo.vw_low_stock SET stock_qty = 100 WHERE product_id = 3;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
SELECT * FROM dbo.vw_low_stock;
GO

USE RetailDay9;
GO
IF TYPE_ID('dbo.OrderLineType') IS NULL
    CREATE TYPE dbo.OrderLineType AS TABLE (product_id INT PRIMARY KEY, quantity INT NOT NULL);
GO
CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @customer_id INT,
    @lines dbo.OrderLineType READONLY,
    @order_no VARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @order_no = NULL;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE customer_id = @customer_id)
            THROW 50001, 'Unknown customer.', 1;
        IF NOT EXISTS (SELECT 1 FROM @lines) OR EXISTS (SELECT 1 FROM @lines WHERE quantity <= 0)
            THROW 50002, 'Order needs lines with positive quantities.', 1;
        -- UPDLOCK holds the stock rows so two orders cannot sell the same units
        IF EXISTS (SELECT 1 FROM @lines l
                   LEFT JOIN dbo.Products p WITH (UPDLOCK, HOLDLOCK) ON p.product_id = l.product_id
                   WHERE p.product_id IS NULL OR p.stock_qty < l.quantity)
            THROW 50003, 'Unknown product or insufficient stock.', 1;

        SET @order_no = CONCAT('ORD-', NEXT VALUE FOR dbo.seq_OrderNo);
        INSERT dbo.Orders (order_no, customer_id) VALUES (@order_no, @customer_id);
        DECLARE @order_id INT = SCOPE_IDENTITY();

        INSERT dbo.OrderLines (order_id, product_id, quantity, unit_price)
        SELECT @order_id, l.product_id, l.quantity, p.unit_price
        FROM @lines l JOIN dbo.Products p ON p.product_id = l.product_id;

        UPDATE p SET p.stock_qty = p.stock_qty - l.quantity
        FROM dbo.Products p JOIN @lines l ON l.product_id = p.product_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @order_no = NULL;
        THROW;
    END CATCH
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax (@order_id INT, @tax_rate DECIMAL(5,2) = 18)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN (SELECT CAST(SUM(quantity * unit_price) * (1 + @tax_rate / 100) AS DECIMAL(12,2))
            FROM dbo.OrderLines WHERE order_id = @order_id);
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders (@customer_id INT)
RETURNS TABLE
AS
RETURN
    SELECT order_id, order_no, order_date, status,
           dbo.fn_OrderTotalWithTax(order_id, DEFAULT) AS total_with_tax
    FROM dbo.Orders
    WHERE customer_id = @customer_id;
GO
-- Test: successful order
DECLARE @l dbo.OrderLineType, @no VARCHAR(20);
INSERT @l VALUES (1,2),(2,1);
EXEC dbo.usp_PlaceOrder @customer_id = 1, @lines = @l, @order_no = @no OUTPUT;
SELECT @no AS new_order_no;
GO
-- Test: insufficient stock, nothing is saved
DECLARE @l dbo.OrderLineType, @no VARCHAR(20);
INSERT @l VALUES (1,9999);
BEGIN TRY
    EXEC dbo.usp_PlaceOrder 1, @l, @no OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO
SELECT * FROM dbo.fn_CustomerOrders(1);
SELECT dbo.fn_OrderTotalWithTax(1, DEFAULT) AS total_with_tax;
GO
/*
COMPARISON
Feature            usp_PlaceOrder      fn_OrderTotalWithTax   fn_CustomerOrders
Type               Stored procedure    Scalar function        Inline table-valued
Returns            OUTPUT, result sets One value              A table
Use inside SELECT  No                  Yes                    Yes, in FROM
Changes data       Yes                 No                     No
Transaction/TRY    Yes                 No                     No
*/

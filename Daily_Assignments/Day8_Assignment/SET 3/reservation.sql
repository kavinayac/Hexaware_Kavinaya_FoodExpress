IF DB_ID('RetailStockDB') IS NULL CREATE DATABASE RetailStockDB;
GO
USE RetailStockDB;
GO
DROP PROCEDURE IF EXISTS dbo.usp_PlaceOrder;
DROP PROCEDURE IF EXISTS dbo.usp_ReleaseOrder;
DROP TYPE IF EXISTS dbo.OrderLineType;
DROP TABLE IF EXISTS dbo.OrderLine;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Product;
GO
CREATE TABLE dbo.Product (
    product_id INT PRIMARY KEY, product_name VARCHAR(50) NOT NULL,
    category VARCHAR(30) NOT NULL, price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0));
CREATE TABLE dbo.Orders (
    order_id INT IDENTITY(1001,1) PRIMARY KEY, order_date DATE NOT NULL,
    customer VARCHAR(50) NOT NULL, status VARCHAR(10) NOT NULL);
CREATE TABLE dbo.OrderLine (
    order_id INT NOT NULL REFERENCES dbo.Orders(order_id),
    product_id INT NOT NULL REFERENCES dbo.Product(product_id),
    quantity INT NOT NULL CHECK (quantity > 0), unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id));
CREATE TYPE dbo.OrderLineType AS TABLE (product_id INT PRIMARY KEY, quantity INT NOT NULL CHECK (quantity > 0));
GO
INSERT INTO dbo.Product VALUES
 (1,'Laptop','Electronics',55000,10),
 (2,'Phone','Electronics',20000,40),
 (3,'Headphones','Electronics',2000,25),
 (4,'Camera','Electronics',30000,5),
 (5,'Shirt','Apparel',800,100),
 (6,'Jeans','Apparel',1500,30),
 (7,'Jacket','Apparel',2500,8),
 (8,'Cap','Apparel',300,90);
INSERT INTO dbo.Orders (order_date, customer, status) VALUES
 ('2026-09-15','Past sales','Paid'),
 ('2026-10-15','Past sales','Paid'),
 ('2026-11-15','Past sales','Paid');
INSERT INTO dbo.OrderLine VALUES
 (1001,1,4,55000),
 (1001,2,10,20000),
 (1001,3,20,2000),
 (1001,4,2,30000),
 (1001,5,30,800),
 (1001,6,15,1500),
 (1001,7,5,2500),
 (1001,8,25,300),
 (1002,1,6,55000),
 (1002,2,8,20000),
 (1002,3,25,2000),
 (1002,4,3,30000),
 (1002,5,40,800),
 (1002,6,12,1500),
 (1002,7,9,2500),
 (1002,8,20,300),
 (1003,1,5,55000),
 (1003,2,12,20000),
 (1003,3,15,2000),
 (1003,4,4,30000),
 (1003,5,35,800),
 (1003,6,18,1500),
 (1003,7,14,2500),
 (1003,8,30,300);
GO

-- Reserve stock and create the order
CREATE PROCEDURE dbo.usp_PlaceOrder
    @customer VARCHAR(50), @lines dbo.OrderLineType READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM @lines) THROW 50001, 'Order has no lines.', 1;
        BEGIN TRAN;

        -- 1. Decrement stock only where enough is available
        UPDATE p SET p.stock = p.stock - l.quantity
        FROM dbo.Product p JOIN @lines l ON l.product_id = p.product_id
        WHERE p.stock >= l.quantity;

        IF @@ROWCOUNT <> (SELECT COUNT(*) FROM @lines)
            THROW 50002, 'Insufficient stock or unknown product. Order rolled back.', 1;

        -- 2. Insert the order
        INSERT INTO dbo.Orders (order_date, customer, status) VALUES (GETDATE(), @customer, 'Reserved');
        DECLARE @order_id INT = SCOPE_IDENTITY();

        -- 3. Insert the order lines
        INSERT INTO dbo.OrderLine (order_id, product_id, quantity, unit_price)
        SELECT @order_id, l.product_id, l.quantity, p.price
        FROM @lines l JOIN dbo.Product p ON p.product_id = l.product_id;

        COMMIT TRAN;
        PRINT CONCAT('Order placed: ', @order_id);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.usp_ReleaseOrder @order_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        UPDATE dbo.Orders SET status = 'Cancelled' WHERE order_id = @order_id AND status = 'Reserved';
        IF @@ROWCOUNT = 0 THROW 50003, 'No reserved order to release.', 1;

        UPDATE p SET p.stock = p.stock + ol.quantity
        FROM dbo.Product p JOIN dbo.OrderLine ol ON ol.product_id = p.product_id
        WHERE ol.order_id = @order_id;
        COMMIT TRAN;
        PRINT 'Payment failed: stock released.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Test 1: successful order
DECLARE @ok dbo.OrderLineType;
INSERT INTO @ok VALUES (1, 2), (3, 3);
EXEC dbo.usp_PlaceOrder 'Anitha', @ok;
SELECT 'After order' AS stage, product_name, stock FROM dbo.Product WHERE product_id IN (1,3);

-- Test 2: rollback proof 
DECLARE @bad dbo.OrderLineType;
INSERT INTO @bad VALUES (2, 5), (4, 50);
SELECT 'Before' AS stage, product_name, stock, (SELECT COUNT(*) FROM dbo.Orders) AS orders,
       (SELECT COUNT(*) FROM dbo.OrderLine) AS order_lines
FROM dbo.Product WHERE product_id IN (2,4);
BEGIN TRY EXEC dbo.usp_PlaceOrder 'Bala', @bad; END TRY
BEGIN CATCH PRINT CONCAT('Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE()); END CATCH;
SELECT 'After' AS stage, product_name, stock, (SELECT COUNT(*) FROM dbo.Orders) AS orders,
       (SELECT COUNT(*) FROM dbo.OrderLine) AS order_lines
FROM dbo.Product WHERE product_id IN (2,4);

-- Test 3: payment failure releases the stock
DECLARE @id INT = (SELECT MAX(order_id) FROM dbo.Orders WHERE status = 'Reserved');
EXEC dbo.usp_ReleaseOrder @id;
SELECT 'After release' AS stage, product_name, stock FROM dbo.Product WHERE product_id IN (1,3);
GO

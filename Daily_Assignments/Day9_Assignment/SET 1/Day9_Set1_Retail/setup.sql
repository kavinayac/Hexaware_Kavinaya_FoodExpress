-- Run first: sample schema and data (re-runnable)
IF DB_ID('RetailDay9') IS NULL CREATE DATABASE RetailDay9;
GO
USE RetailDay9;
GO
DROP TABLE IF EXISTS dbo.OrderFollowUps, dbo.OrderLines, dbo.Orders, dbo.Products, dbo.Suppliers, dbo.Customers;
DROP SEQUENCE IF EXISTS dbo.seq_OrderNo;
GO
CREATE TABLE dbo.Customers (customer_id INT PRIMARY KEY, customer_name NVARCHAR(100) NOT NULL);
CREATE TABLE dbo.Suppliers (supplier_id INT PRIMARY KEY, supplier_name NVARCHAR(100) NOT NULL);
CREATE TABLE dbo.Products (
    product_id INT PRIMARY KEY,
    product_name NVARCHAR(100) NOT NULL,
    supplier_id INT NOT NULL REFERENCES dbo.Suppliers,
    cost_price DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    stock_qty INT NOT NULL CHECK (stock_qty >= 0),
    reorder_level INT NOT NULL
);
CREATE SEQUENCE dbo.seq_OrderNo AS INT START WITH 1001;
CREATE TABLE dbo.Orders (
    order_id INT IDENTITY PRIMARY KEY,
    order_no VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL REFERENCES dbo.Customers,
    order_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','Shipped','Delivered','Cancelled'))
);
CREATE TABLE dbo.OrderLines (
    order_id INT NOT NULL REFERENCES dbo.Orders,
    product_id INT NOT NULL REFERENCES dbo.Products,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
CREATE TABLE dbo.OrderFollowUps (
    followup_id INT IDENTITY PRIMARY KEY,
    order_id INT NOT NULL REFERENCES dbo.Orders,
    followup_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    note NVARCHAR(200) NOT NULL
);
GO
INSERT dbo.Customers VALUES (1,N'Asha'),(2,N'Ravi');
INSERT dbo.Suppliers VALUES (1,N'FreshCo'),(2,N'HomeGoods');
INSERT dbo.Products VALUES
 (1,N'Rice 5 kg',1,300,380,50,10),
 (2,N'Sunflower Oil 1 L',1,110,140,8,10),
 (3,N'Detergent 1 kg',2,90,125,4,15);
INSERT dbo.Orders (order_no,customer_id,order_date,status) VALUES
 ('ORD-901',1,DATEADD(DAY,-6,SYSDATETIME()),'Pending'),
 ('ORD-902',2,DATEADD(DAY,-4,SYSDATETIME()),'Pending'),
 ('ORD-903',1,DATEADD(DAY,-1,SYSDATETIME()),'Pending'),
 ('ORD-904',2,DATEADD(DAY,-8,SYSDATETIME()),'Delivered');
INSERT dbo.OrderLines
SELECT o.order_id, v.product_id, v.quantity, v.price
FROM (VALUES ('ORD-901',1,2,380),('ORD-902',2,3,140),('ORD-903',3,1,125),('ORD-904',1,1,380))
     v(order_no,product_id,quantity,price)
JOIN dbo.Orders o ON o.order_no = v.order_no;
GO

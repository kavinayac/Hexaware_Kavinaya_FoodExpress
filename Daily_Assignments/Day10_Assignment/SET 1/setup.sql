IF DB_ID('RetailDay10') IS NULL CREATE DATABASE RetailDay10;
GO
USE RetailDay10;
GO
DROP TABLE IF EXISTS dbo.product_price;
DROP TABLE IF EXISTS dbo.price_rejected;
DROP TABLE IF EXISTS dbo.price_audit;
GO
CREATE TABLE dbo.product_price (
    product_id INT PRIMARY KEY,
    product_name NVARCHAR(100) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.price_audit (
    audit_id INT IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    changed_by NVARCHAR(128) NOT NULL,
    changed_at DATETIME2 NOT NULL
) WITH (LEDGER = ON (APPEND_ONLY = ON));
CREATE TABLE dbo.price_rejected (
    rejected_id INT IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2) NULL,
    attempted_price DECIMAL(10,2) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    attempted_by NVARCHAR(128) NOT NULL,
    attempted_at DATETIME2 NOT NULL
);
INSERT dbo.product_price VALUES
 (1,N'Rice 5 kg',300,380),
 (2,N'Sunflower Oil 1 L',110,140),
 (3,N'Detergent 1 kg',90,125);
GO

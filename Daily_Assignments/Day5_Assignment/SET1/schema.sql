IF DB_ID('RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

-- Drop existing tables (child tables first)
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Warehouse;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS Category;
GO

-- 1. CATEGORY TABLE
CREATE TABLE Category (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(80) NOT NULL UNIQUE
);

-- 2. SUPPLIER TABLE
CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL UNIQUE,
    SupplierPhone VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT CK_Supplier_Phone
        CHECK (SupplierPhone NOT LIKE '%[^0-9]%')
);

-- 3. WAREHOUSE TABLE
CREATE TABLE Warehouse (
    WarehouseID INT PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL UNIQUE,
    City VARCHAR(80) NOT NULL
);

-- 4. PRODUCT TABLE
CREATE TABLE Product (
    SKU VARCHAR(20) PRIMARY KEY,
    ProductName VARCHAR(120) NOT NULL UNIQUE,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL DEFAULT 0,
    IsDiscontinued BIT NOT NULL DEFAULT 0,

    CONSTRAINT CK_Product_SKU
        CHECK (SKU LIKE 'SKU-[0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Product_Price
        CHECK (UnitPrice >= 0),
    CONSTRAINT FK_Product_Category
        FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Product_Supplier
        FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

-- 5. INVENTORY TABLE
CREATE TABLE Inventory (
    SKU VARCHAR(20) NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 5,

    PRIMARY KEY (SKU, WarehouseID),
    CONSTRAINT CK_Inventory_Quantity
        CHECK (Quantity >= 0),
    CONSTRAINT CK_Inventory_Reorder
        CHECK (ReorderLevel >= 0),
    CONSTRAINT FK_Inventory_Product
        FOREIGN KEY (SKU) REFERENCES Product(SKU)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Warehouse
        FOREIGN KEY (WarehouseID) REFERENCES Warehouse(WarehouseID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
GO

-- VERIFY TABLES
SELECT name FROM sys.tables ORDER BY name;

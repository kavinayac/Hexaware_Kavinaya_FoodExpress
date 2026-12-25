USE RetailInventoryDB;

-- 1. CATEGORY: 10 rows
INSERT INTO Category VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Home Appliances'),
(4, 'Furniture'),
(5, 'Sports'),
(6, 'Beauty'),
(7, 'Groceries'),
(8, 'Toys'),
(9, 'Fashion'),
(10, 'Automotive');


-- 2. SUPPLIER: 10 rows
INSERT INTO Supplier VALUES
(1, 'Nova Supplies', '9000000001'),
(2, 'Bright Distributors', '9000000002'),
(3, 'GreenLeaf Traders', '9000000003'),
(4, 'Urban Wholesale', '9000000004'),
(5, 'Prime Source', '9000000005'),
(6, 'Galaxy Imports', '9000000006'),
(7, 'ValueMart Supply', '9000000007'),
(8, 'Classic Vendors', '9000000008'),
(9, 'NextGen Products', '9000000009'),
(10, 'Omni Retail Supply', '9000000010');


-- 3. WAREHOUSE: 10 rows
INSERT INTO Warehouse VALUES
(1, 'Central Warehouse', 'Chennai'),
(2, 'North Warehouse', 'Coimbatore'),
(3, 'South Warehouse', 'Madurai'),
(4, 'East Warehouse', 'Trichy'),
(5, 'West Warehouse', 'Salem'),
(6, 'Airport Warehouse', 'Bengaluru'),
(7, 'Harbour Warehouse', 'Kochi'),
(8, 'City Warehouse', 'Hyderabad'),
(9, 'Express Warehouse', 'Mumbai'),
(10, 'National Warehouse', 'Delhi');


-- 4. PRODUCT: 13 rows (3 discontinued)
INSERT INTO Product
(SKU, ProductName, CategoryID, SupplierID, UnitPrice, IsDiscontinued)
VALUES
('SKU-1001', 'Wireless Mouse', 1, 1, 599.00, 0),
('SKU-1002', 'Python Basics', 2, 2, 450.00, 0),
('SKU-1003', 'Mixer Grinder', 3, 3, 2499.00, 0),
('SKU-1004', 'Office Chair', 4, 4, 5499.00, 0),
('SKU-1005', 'Football', 5, 5, 899.00, 0),
('SKU-1006', 'Face Wash', 6, 6, 199.00, 0),
('SKU-1007', 'Organic Rice 5kg', 7, 7, 650.00, 0),
('SKU-1008', 'Building Blocks', 8, 8, 799.00, 0),
('SKU-1009', 'Cotton T-Shirt', 9, 9, 499.00, 0),
('SKU-1010', 'Car Phone Holder', 10, 10, 350.00, 0),
('SKU-1013', 'Bluetooth Speaker', 1, 9, 1999.00, 1),
('SKU-1012', 'Yoga Mat', 5, 5, 749.00, 1),
('SKU-1011', 'LED Desk Lamp', 1, 1, 1299.00, 1);


-- 5. INVENTORY: 13 rows
INSERT INTO Inventory
(SKU, WarehouseID, Quantity, ReorderLevel)
VALUES
('SKU-1001', 1, 120, 20),
('SKU-1002', 2, 45, 10),
('SKU-1003', 3, 18, 5),
('SKU-1004', 4, 12, 3),
('SKU-1005', 5, 60, 15),
('SKU-1006', 6, 90, 20),
('SKU-1007', 7, 35, 10),
('SKU-1008', 8, 25, 8),
('SKU-1009', 9, 75, 15),
('SKU-1010', 10, 0, 5),
('SKU-1013', 9, 0, 3),
('SKU-1012', 5, 9, 4),
('SKU-1011', 1, 5, 2);


-- Verify inserted records
SELECT * FROM Category;
SELECT * FROM Supplier;
SELECT * FROM Warehouse;
SELECT * FROM Product;
SELECT * FROM Inventory;

-- Failing insert 1: duplicate primary key (SKU-1001)
-- Expected SQL Server error: 2627 duplicate key
BEGIN TRY
    INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU-1001', 'Duplicate Mouse', 1, 1, 500);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Failing insert 2: missing parent (CategoryID 999)
-- Expected SQL Server error: 547 foreign key
BEGIN TRY
    INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU-1099', 'Unknown Product', 999, 1, 100);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Failing insert 3: negative quantity
-- Expected SQL Server error: 547 CHECK constraint
BEGIN TRY
    INSERT INTO Inventory (SKU, WarehouseID, Quantity, ReorderLevel)
    VALUES ('SKU-1002', 10, -5, 2);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Failing insert 4: NULL in a mandatory column
-- Expected SQL Server error: 515 cannot insert NULL
BEGIN TRY
    INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU-1098', NULL, 1, 1, 100);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

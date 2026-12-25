USE RetailInventoryDB;
GO

-- Correct a supplier phone number (before and after)
SELECT * FROM Supplier WHERE SupplierID = 1;
UPDATE Supplier SET SupplierPhone = '9111110001' WHERE SupplierID = 1;
SELECT * FROM Supplier WHERE SupplierID = 1;

-- Remove discontinued SKUs (stock rows go by cascade)
SELECT * FROM Product WHERE IsDiscontinued = 1;
SELECT * FROM Inventory WHERE SKU IN ('SKU-1011', 'SKU-1012', 'SKU-1013');
SELECT COUNT(*) AS ProductsBefore FROM Product;
SELECT COUNT(*) AS InventoryBefore FROM Inventory;

DELETE FROM Product WHERE IsDiscontinued = 1;

-- After: both queries return no rows
SELECT * FROM Product WHERE IsDiscontinued = 1;
SELECT * FROM Inventory WHERE SKU IN ('SKU-1011', 'SKU-1012', 'SKU-1013');

SELECT COUNT(*) AS RemainingProducts FROM Product;
SELECT COUNT(*) AS RemainingInventory FROM Inventory;

-- Referential check: supplier still in use, so this is rejected
BEGIN TRY
    DELETE FROM Supplier WHERE SupplierID = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

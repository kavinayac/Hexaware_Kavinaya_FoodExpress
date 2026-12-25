USE BankBranchDB;
GO
DROP TABLE IF EXISTS TestLog;
CREATE TABLE TestLog (ID INT IDENTITY(1,1) PRIMARY KEY, Note VARCHAR(20));
INSERT INTO TestLog (Note) VALUES ('a'), ('b'), ('c');
GO

-- 1. DELETE: rolls back, and does not reset identity
BEGIN TRAN;
    DELETE FROM TestLog;
    SELECT COUNT(*) AS RowsAfterDelete, IDENT_CURRENT('TestLog') AS IdentityValue FROM TestLog;
ROLLBACK;
SELECT COUNT(*) AS RowsAfterRollback FROM TestLog;
DELETE FROM TestLog;
INSERT INTO TestLog (Note) VALUES ('d');
SELECT * FROM TestLog;   -- ID = 4
GO

-- 2. TRUNCATE: rolls back inside a transaction, and resets identity
TRUNCATE TABLE TestLog;
INSERT INTO TestLog (Note) VALUES ('a'), ('b'), ('c');
BEGIN TRAN;
    TRUNCATE TABLE TestLog;
    SELECT COUNT(*) AS RowsAfterTruncate, IDENT_CURRENT('TestLog') AS IdentityValue FROM TestLog;
ROLLBACK;
SELECT COUNT(*) AS RowsAfterRollback, IDENT_CURRENT('TestLog') AS IdentityValue FROM TestLog;
TRUNCATE TABLE TestLog;
INSERT INTO TestLog (Note) VALUES ('d');
SELECT * FROM TestLog;   -- ID = 1
GO

-- 3. DROP: removes data, structure and identity; rolls back inside a transaction
BEGIN TRAN;
    DROP TABLE TestLog;
    SELECT OBJECT_ID('TestLog') AS ObjectIdAfterDrop;      -- NULL
ROLLBACK;
SELECT OBJECT_ID('TestLog') AS ObjectIdAfterRollback;      -- not NULL
DROP TABLE TestLog;
SELECT OBJECT_ID('TestLog') AS ObjectIdAfterCommit;        -- NULL
GO

IF DB_ID('BankBranchDB') IS NULL
    CREATE DATABASE BankBranchDB;
GO
USE BankBranchDB;
GO

DROP TABLE IF EXISTS LastTransaction;
DROP TABLE IF EXISTS Account;
DROP TABLE IF EXISTS RelationshipManager;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Branch;
GO

CREATE TABLE Branch (
    BranchID   INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName   VARCHAR(100) NOT NULL,
    Address    VARCHAR(200) NOT NULL,
    CONSTRAINT UQ_Customer UNIQUE (FullName, Address)
);

CREATE TABLE RelationshipManager (
    ManagerID   INT IDENTITY(1,1) PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,
    BranchID    INT NOT NULL,
    CONSTRAINT UQ_Manager UNIQUE (BranchID, ManagerName),
    CONSTRAINT FK_Manager_Branch FOREIGN KEY (BranchID)
        REFERENCES Branch(BranchID) ON DELETE NO ACTION
);

CREATE TABLE Account (
    AccountID     INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber CHAR(10) NOT NULL UNIQUE,
    AccountType   VARCHAR(10) NOT NULL,
    Balance       DECIMAL(14,2) NOT NULL DEFAULT 0,
    OpenedOn      DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CustomerID    INT NOT NULL,
    ManagerID     INT NOT NULL,
    CONSTRAINT CK_Account_Number
        CHECK (AccountNumber NOT LIKE '%[^0-9]%' AND LEN(AccountNumber) = 10),
    CONSTRAINT CK_Account_Type
        CHECK (AccountType IN ('Savings', 'Current', 'Salary')),
    CONSTRAINT CK_Account_Savings
        CHECK (AccountType <> 'Savings' OR Balance >= 0),
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID) ON DELETE NO ACTION,
    CONSTRAINT FK_Account_Manager FOREIGN KEY (ManagerID)
        REFERENCES RelationshipManager(ManagerID) ON DELETE NO ACTION
);

CREATE TABLE LastTransaction (
    AccountID   INT PRIMARY KEY,
    Description VARCHAR(200) NOT NULL,
    CONSTRAINT FK_LastTxn_Account FOREIGN KEY (AccountID)
        REFERENCES Account(AccountID) ON DELETE CASCADE
);
GO

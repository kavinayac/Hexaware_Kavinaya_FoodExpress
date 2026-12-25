IF DB_ID('BankDay10') IS NULL CREATE DATABASE BankDay10;
GO
USE BankDay10;
GO
DROP VIEW IF EXISTS dbo.vw_accounts;
DROP TABLE IF EXISTS dbo.account_transaction;
DROP TABLE IF EXISTS dbo.accounts;
DROP TABLE IF EXISTS dbo.transaction_audit;
DROP TABLE IF EXISTS dbo.balance_audit;
DROP TABLE IF EXISTS dbo.trg_demo;
GO
CREATE TABLE dbo.accounts (
    account_id INT PRIMARY KEY,
    customer_name NVARCHAR(100) NOT NULL,
    account_type VARCHAR(10) NOT NULL CHECK (account_type IN ('Savings','Current')),
    balance DECIMAL(12,2) NOT NULL
);
CREATE TABLE dbo.account_transaction (
    txn_id INT IDENTITY PRIMARY KEY,
    account_id INT NOT NULL REFERENCES dbo.accounts,
    txn_type VARCHAR(10) NOT NULL,
    amount DECIMAL(12,2) NOT NULL
);
CREATE TABLE dbo.transaction_audit (
    audit_id INT IDENTITY PRIMARY KEY,
    txn_id INT NOT NULL,
    action VARCHAR(6) NOT NULL,
    old_amount DECIMAL(12,2) NULL,
    new_amount DECIMAL(12,2) NULL,
    changed_by NVARCHAR(128) NOT NULL,
    changed_at DATETIME2 NOT NULL
) WITH (LEDGER = ON (APPEND_ONLY = ON));
CREATE TABLE dbo.balance_audit (
    audit_id INT IDENTITY PRIMARY KEY,
    account_id INT NOT NULL,
    old_balance DECIMAL(12,2) NOT NULL,
    new_balance DECIMAL(12,2) NOT NULL,
    changed_by NVARCHAR(128) NOT NULL,
    changed_at DATETIME2 NOT NULL
) WITH (LEDGER = ON (APPEND_ONLY = ON));
INSERT dbo.accounts VALUES
 (1,N'Asha','Savings',5000),
 (2,N'Ravi','Savings',3000),
 (3,N'Meena','Current',500),
 (4,N'Arjun','Savings',800),
 (5,N'Divya','Savings',10000);
GO
CREATE VIEW dbo.vw_accounts AS
SELECT account_id, customer_name, account_type, balance FROM dbo.accounts;
GO

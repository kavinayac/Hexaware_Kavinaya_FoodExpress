
IF DB_ID('InsuranceDay9') IS NULL CREATE DATABASE InsuranceDay9;
GO
USE InsuranceDay9;
GO
DROP TABLE IF EXISTS dbo.PolicyAudit, dbo.Claims, dbo.Policies, dbo.Agents, dbo.Customers;
GO
CREATE TABLE dbo.Customers (
    customer_id INT PRIMARY KEY,
    customer_name NVARCHAR(100) NOT NULL,
    city NVARCHAR(50) NOT NULL,
    email NVARCHAR(100) NOT NULL,
    national_id VARCHAR(20) NOT NULL,   
    date_of_birth DATE NOT NULL,          
    bank_account VARCHAR(30) NOT NULL    
);
CREATE TABLE dbo.Agents (agent_id INT PRIMARY KEY, agent_name NVARCHAR(100) NOT NULL);
CREATE TABLE dbo.Policies (
    policy_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES dbo.Customers,
    agent_id INT NOT NULL REFERENCES dbo.Agents,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Active','Lapsed','Cancelled')),
    base_premium DECIMAL(10,2) NOT NULL,
    current_premium DECIMAL(10,2) NOT NULL,
    no_claim_years INT NOT NULL,
    renewal_date DATE NOT NULL,
    premium_due_date DATE NOT NULL,
    premium_paid BIT NOT NULL
);
CREATE TABLE dbo.Claims (
    claim_id INT IDENTITY PRIMARY KEY,
    policy_id INT NOT NULL REFERENCES dbo.Policies,
    claim_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Pending','Approved','Rejected'))
);
-- No foreign keys or checks: it is the target of OUTPUT ... INTO
CREATE TABLE dbo.PolicyAudit (
    audit_id INT IDENTITY PRIMARY KEY,
    policy_id INT NOT NULL,
    action VARCHAR(20) NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    old_premium DECIMAL(10,2),
    new_premium DECIMAL(10,2),
    audit_time DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO
INSERT dbo.Customers VALUES
 (1,N'Meena',N'Chennai',N'meena@example.com','SAMPLE-1','1990-01-01','SAMPLE-ACC-1'),
 (2,N'Arjun',N'Salem',N'arjun@example.com','SAMPLE-2','1985-05-05','SAMPLE-ACC-2'),
 (3,N'Divya',N'Madurai',N'divya@example.com','SAMPLE-3','1995-09-09','SAMPLE-ACC-3');
INSERT dbo.Agents VALUES (1,N'Kumar'),(2,N'Priya');
DECLARE @t DATE = GETDATE();
INSERT dbo.Policies VALUES
 (101,1,1,'Active',   12000,10800,1,DATEADD(DAY,10,@t),DATEADD(DAY,10,@t), 1),
 (102,2,1,'Active',   15000,15000,0,DATEADD(DAY,20,@t),DATEADD(DAY,20,@t), 1),
 (103,3,2,'Active',    9000, 7200,2,DATEADD(DAY,25,@t),DATEADD(DAY,-10,@t),0),
 (104,1,2,'Active',   20000,20000,0,DATEADD(DAY,90,@t),DATEADD(DAY,-40,@t),0),
 (105,2,2,'Cancelled', 8000, 8000,0,DATEADD(DAY,5,@t), DATEADD(DAY,5,@t),  1);
INSERT dbo.Claims (policy_id, claim_date, status) VALUES (102, DATEADD(DAY,-5,@t), 'Pending');
GO

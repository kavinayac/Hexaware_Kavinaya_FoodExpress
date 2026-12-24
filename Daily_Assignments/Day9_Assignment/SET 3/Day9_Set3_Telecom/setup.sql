IF DB_ID('TelecomDay9') IS NULL CREATE DATABASE TelecomDay9;
GO
USE TelecomDay9;
GO
DROP TABLE IF EXISTS dbo.Notifications, dbo.Recharges, dbo.Subscribers, dbo.Plans;
GO
CREATE TABLE dbo.Plans (
    plan_id INT PRIMARY KEY,
    plan_name NVARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    validity_days INT NOT NULL,
    is_active BIT NOT NULL
);
CREATE TABLE dbo.Subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name NVARCHAR(100) NOT NULL,
    subscriber_type VARCHAR(10) NOT NULL CHECK (subscriber_type IN ('Prepaid','Postpaid')),
    balance DECIMAL(10,2) NOT NULL,
    expiry_date DATE NULL
);
CREATE TABLE dbo.Recharges (
    recharge_id INT IDENTITY PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES dbo.Subscribers,
    plan_id INT NOT NULL REFERENCES dbo.Plans,
    amount DECIMAL(10,2) NOT NULL,
    recharged_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
CREATE TABLE dbo.Notifications (
    notification_id INT IDENTITY PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES dbo.Subscribers,
    message NVARCHAR(200) NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO
INSERT dbo.Plans VALUES (1,N'Basic',199,28,1),(2,N'Plus',399,56,1),(3,N'Old Saver',99,14,0);
INSERT dbo.Subscribers VALUES
 (1,N'Anu','Prepaid', 20,DATEADD(DAY,5,GETDATE())),
 (2,N'Bala','Prepaid',200,DATEADD(DAY,20,GETDATE())),
 (3,N'Charu','Prepaid',45,DATEADD(DAY,-2,GETDATE())),
 (4,N'Dinesh','Postpaid',0,NULL),
 (5,N'Esha','Prepaid', 50,DATEADD(DAY,10,GETDATE()));
INSERT dbo.Subscribers
SELECT value, CONCAT(N'User ', value),
       CASE WHEN value % 5 = 0 THEN 'Postpaid' ELSE 'Prepaid' END,
       value % 200, DATEADD(DAY, value % 30, GETDATE())
FROM GENERATE_SERIES(6, 10000);
GO

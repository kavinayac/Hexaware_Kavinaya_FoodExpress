IF DB_ID('TelecomDB') IS NULL
    CREATE DATABASE TelecomDB;
GO
USE TelecomDB;
GO
DROP TABLE IF EXISTS Invoices;
DROP TABLE IF EXISTS CallRecords;
DROP TABLE IF EXISTS Subscribers;
DROP TABLE IF EXISTS Plans;
GO
CREATE TABLE Plans (
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(30) NOT NULL UNIQUE,
    MonthlyFee DECIMAL(10,2) NOT NULL CHECK (MonthlyFee > 0),
    DataLimitGB DECIMAL(8,2) NOT NULL CHECK (DataLimitGB > 0)
);
CREATE TABLE Subscribers (
    SubscriberID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Circle VARCHAR(40) NOT NULL,
    PlanID INT NOT NULL REFERENCES Plans(PlanID)
);
CREATE TABLE CallRecords (
    CallID INT PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES Subscribers(SubscriberID),
    UsageDate DATE NOT NULL,
    Minutes INT NULL CHECK (Minutes >= 0),
    DataGB DECIMAL(8,2) NULL CHECK (DataGB >= 0)
);
CREATE TABLE Invoices (
    InvoiceID INT PRIMARY KEY,
    SubscriberID INT NOT NULL REFERENCES Subscribers(SubscriberID),
    InvoiceDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    PaidOn DATE NULL,
    CHECK (DueDate >= InvoiceDate)
);
GO
INSERT INTO Plans (PlanID, PlanName, MonthlyFee, DataLimitGB) VALUES
(1, 'Basic', 199, 10),
(2, 'Standard', 399, 30),
(3, 'Premium', 699, 75),
(4, 'Unlimited Plus', 999, 150);
INSERT INTO Subscribers (SubscriberID, FullName, Circle, PlanID) VALUES
(1, 'Aarav Sharma', 'Chennai', 1),
(2, 'Diya Patel', 'Chennai', 2),
(3, 'Ishaan Reddy', 'Chennai', 3),
(4, 'Ananya Gupta', 'Coimbatore', 2),
(5, 'Vivaan Singh', 'Coimbatore', 1),
(6, 'Saanvi Rao', 'Coimbatore', 4),
(7, 'Aditya Joshi', 'Madurai', 2),
(8, 'Kavya Pillai', 'Madurai', 3),
(9, 'Rohan Mehta', 'Madurai', 1),
(10, 'Nisha Verma', 'Bengaluru', 2),
(11, 'Arjun Nair', 'Bengaluru', 4),
(12, 'Meera Krishnan', 'Bengaluru', 3),
(13, 'Harini Suresh', 'Chennai', 1),
(14, 'Rahul Menon', 'Madurai', 2);
INSERT INTO CallRecords (CallID, SubscriberID, UsageDate, Minutes, DataGB) VALUES
(1, 1, '2026-11-10', 220, 8.5),
(2, 1, '2026-12-10', 180, 12.4),
(3, 2, '2026-11-10', 410, 22.0),
(4, 2, '2026-12-10', 365, 31.5),
(5, 3, '2026-11-10', 520, 60.2),
(6, 3, '2026-12-10', 480, 58.0),
(7, 4, '2026-11-10', 300, 28.4),
(8, 4, '2026-12-10', 270, 26.1),
(9, 5, '2026-11-10', 150, 9.0),
(10, 5, '2026-12-10', 130, 11.2),
(11, 6, '2026-11-10', 900, 140.5),
(12, 6, '2026-12-10', 850, 162.3),
(13, 7, '2026-11-10', 260, 19.8),
(14, 7, '2026-12-10', 240, 21.0),
(15, 8, '2026-11-10', 610, 70.1),
(16, 8, '2026-12-10', 590, 79.6),
(17, 9, '2026-11-10', 95, 4.2),
(18, 9, '2026-12-10', 110, 6.8),
(19, 10, '2026-11-10', 330, 33.5),
(20, 10, '2026-12-10', 310, 24.9),
(21, 11, '2026-11-10', 720, 120.0),
(22, 11, '2026-12-10', 700, 110.4),
(23, 12, '2026-11-10', 450, 55.3),
(24, 12, '2026-12-10', 430, 49.7);
INSERT INTO Invoices (InvoiceID, SubscriberID, InvoiceDate, DueDate, Amount, PaidOn) VALUES
(1, 1, '2026-10-15', '2026-10-30', 199, NULL),
(2, 2, '2026-10-15', '2026-10-30', 399, '2026-10-22'),
(3, 3, '2026-10-15', '2026-10-30', 699, '2026-10-22'),
(4, 4, '2026-10-15', '2026-10-30', 399, '2026-11-05'),
(5, 5, '2026-10-15', '2026-10-30', 199, NULL),
(6, 6, '2026-10-15', '2026-10-30', 999, '2026-10-22'),
(7, 7, '2026-10-15', '2026-10-30', 399, '2026-10-22'),
(8, 8, '2026-10-15', '2026-10-30', 699, '2026-10-22'),
(9, 9, '2026-10-15', '2026-10-30', 199, '2026-11-05'),
(10, 10, '2026-10-15', '2026-10-30', 399, '2026-10-22'),
(11, 11, '2026-10-15', '2026-10-30', 999, '2026-10-22'),
(12, 12, '2026-10-15', '2026-10-30', 699, '2026-10-22'),
(13, 13, '2026-10-15', '2026-10-30', 199, NULL),
(14, 14, '2026-10-15', '2026-10-30', 399, '2026-10-22'),
(15, 1, '2026-11-15', '2026-11-30', 209, '2026-11-22'),
(16, 2, '2026-11-15', '2026-11-30', 419, '2026-12-06'),
(17, 3, '2026-11-15', '2026-11-30', 699, '2026-11-22'),
(18, 4, '2026-11-15', '2026-11-30', 409, '2026-11-22'),
(19, 5, '2026-11-15', '2026-11-30', 219, NULL),
(20, 6, '2026-11-15', '2026-11-30', 999, '2026-11-22'),
(21, 7, '2026-11-15', '2026-11-30', 409, '2026-11-22'),
(22, 8, '2026-11-15', '2026-11-30', 719, '2026-11-22'),
(23, 9, '2026-11-15', '2026-11-30', 199, NULL),
(24, 10, '2026-11-15', '2026-11-30', 409, '2026-11-22'),
(25, 11, '2026-11-15', '2026-11-30', 1019, '2026-11-22'),
(26, 12, '2026-11-15', '2026-11-30', 699, '2026-11-22'),
(27, 13, '2026-11-15', '2026-11-30', 209, NULL),
(28, 14, '2026-11-15', '2026-11-30', 419, '2026-11-22'),
(29, 1, '2026-12-15', '2026-12-30', 219, NULL),
(30, 2, '2026-12-15', '2026-12-30', 439, NULL),
(31, 3, '2026-12-15', '2026-12-30', 699, NULL),
(32, 4, '2026-12-15', '2026-12-30', 419, '2026-12-22'),
(33, 5, '2026-12-15', '2026-12-30', 239, NULL),
(34, 6, '2026-12-15', '2026-12-30', 999, '2026-12-22'),
(35, 7, '2026-12-15', '2026-12-30', 419, NULL),
(36, 8, '2026-12-15', '2026-12-30', 739, '2026-12-22'),
(37, 9, '2026-12-15', '2026-12-30', 199, NULL),
(38, 10, '2026-12-15', '2026-12-30', 419, '2026-12-22'),
(39, 11, '2026-12-15', '2026-12-30', 1039, NULL),
(40, 12, '2026-12-15', '2026-12-30', 699, '2026-12-22'),
(41, 13, '2026-12-15', '2026-12-30', 219, NULL),
(42, 14, '2026-12-15', '2026-12-30', 439, '2026-12-22');
GO

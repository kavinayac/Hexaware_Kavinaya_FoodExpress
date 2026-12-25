IF DB_ID('LogisticsDB') IS NULL
    CREATE DATABASE LogisticsDB;
GO
USE LogisticsDB;
GO
DROP TABLE IF EXISTS DeliveryEvents;
DROP TABLE IF EXISTS Shipments;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Carriers;
DROP TABLE IF EXISTS Hubs;
GO
CREATE TABLE Hubs (HubID INT PRIMARY KEY, HubName VARCHAR(60) NOT NULL UNIQUE, City VARCHAR(40) NOT NULL);
CREATE TABLE Carriers (CarrierID INT PRIMARY KEY, CarrierName VARCHAR(60) NOT NULL UNIQUE);
CREATE TABLE Customers (CustomerID INT PRIMARY KEY, CustomerName VARCHAR(80) NOT NULL, City VARCHAR(40) NOT NULL);
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(80) NOT NULL,
    HubID INT NOT NULL REFERENCES Hubs(HubID),
    SupervisorID INT NULL REFERENCES Employees(EmployeeID)
);
CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT NOT NULL REFERENCES Customers(CustomerID),
    OriginHubID INT NOT NULL REFERENCES Hubs(HubID),
    DestHubID INT NOT NULL REFERENCES Hubs(HubID),
    CarrierID INT NULL REFERENCES Carriers(CarrierID),
    ShipDate DATE NOT NULL,
    PromisedDate DATE NOT NULL,
    DeliveredDate DATE NULL,
    ShippingCost DECIMAL(10,2) NOT NULL CHECK (ShippingCost >= 0)
);
CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT NOT NULL REFERENCES Shipments(ShipmentID),
    EventType VARCHAR(20) NOT NULL,
    EventTime DATETIME2(0) NOT NULL
);
GO
INSERT INTO Hubs (HubID, HubName, City) VALUES
(1, 'Chennai Hub', 'Chennai'),
(2, 'Bengaluru Hub', 'Bengaluru'),
(3, 'Coimbatore Hub', 'Coimbatore'),
(4, 'Madurai Hub', 'Madurai'),
(5, 'Salem Hub', 'Salem');
INSERT INTO Carriers (CarrierID, CarrierName) VALUES
(1, 'BlueLine Logistics'),
(2, 'SwiftCargo'),
(3, 'GreenRoute'),
(4, 'MetroFreight'),
(5, 'Southern Express');
INSERT INTO Customers (CustomerID, CustomerName, City) VALUES
(1, 'Aarav Traders', 'Chennai'),
(2, 'Diya Textiles', 'Coimbatore'),
(3, 'Ishaan Electronics', 'Bengaluru'),
(4, 'Ananya Foods', 'Madurai'),
(5, 'Vivaan Motors', 'Chennai'),
(6, 'Saanvi Pharma', 'Salem'),
(7, 'Aditya Stores', 'Bengaluru');
INSERT INTO Employees (EmployeeID, EmployeeName, HubID, SupervisorID) VALUES
(1, 'Meena Iyer', 1, NULL),
(2, 'Arun Kumar', 1, 1),
(3, 'Priya Raman', 2, 1),
(4, 'Suresh Babu', 3, 1),
(5, 'Divya Nair', 1, 2),
(6, 'Karthik Raja', 2, 3),
(7, 'Lakshmi Devi', 4, 4),
(8, 'Rahul Menon', 5, 4);
INSERT INTO Shipments (ShipmentID, CustomerID, OriginHubID, DestHubID, CarrierID, ShipDate, PromisedDate, DeliveredDate, ShippingCost) VALUES
(101, 1, 2, 1, 1, '2026-11-01', '2026-11-04', '2026-11-04', 1200),
(102, 1, 1, 2, 2, '2026-11-03', '2026-11-06', '2026-11-10', 1500),
(103, 1, 1, 3, 3, '2026-11-06', '2026-11-10', '2026-11-10', 1800),
(104, 1, 1, 4, 1, '2026-11-09', '2026-11-12', '2026-11-17', 2100),
(105, 1, 1, 5, 2, '2026-11-11', '2026-11-14', '2026-11-14', 1700),
(106, 2, 3, 1, 3, '2026-11-13', '2026-11-16', '2026-11-15', 900),
(107, 2, 3, 2, 4, '2026-11-15', '2026-11-19', '2026-11-25', 2500),
(108, 2, 3, 4, 4, '2026-11-19', '2026-11-22', '2026-11-23', 1100),
(109, 3, 2, 3, 1, '2026-11-21', '2026-11-24', '2026-11-24', 1400),
(110, 3, 2, 4, 2, '2026-11-23', '2026-11-27', '2026-12-02', 2300),
(111, 3, 2, 5, 3, '2026-11-26', '2026-11-29', '2026-11-30', 1600),
(112, 4, 4, 1, 4, '2026-11-29', '2026-12-02', '2026-12-06', 1900),
(113, 4, 4, 2, 1, '2026-12-02', '2026-12-06', '2026-12-06', 1300),
(114, 5, 1, 3, 2, '2026-12-06', '2026-12-09', '2026-12-12', 2200),
(115, 5, 1, 2, 4, '2026-12-11', '2026-12-14', '2026-12-20', 2700),
(116, 2, 3, 5, NULL, '2026-12-21', '2026-12-24', NULL, 800),
(117, 3, 2, 1, 1, '2026-12-23', '2026-12-26', NULL, 1000),
(118, 6, 4, 5, NULL, '2026-12-24', '2026-12-27', NULL, 950);
INSERT INTO DeliveryEvents (EventID, ShipmentID, EventType, EventTime) VALUES
(1, 101, 'PickedUp', '2026-11-01 09:00:00'),
(2, 101, 'InTransit', '2026-11-01 18:00:00'),
(3, 101, 'Delivered', '2026-11-04 16:00:00'),
(4, 102, 'PickedUp', '2026-11-03 09:00:00'),
(5, 102, 'InTransit', '2026-11-03 18:00:00'),
(6, 102, 'Delivered', '2026-11-10 16:00:00'),
(7, 103, 'PickedUp', '2026-11-06 09:00:00'),
(8, 103, 'InTransit', '2026-11-06 18:00:00'),
(9, 103, 'Delivered', '2026-11-10 16:00:00'),
(10, 104, 'PickedUp', '2026-11-09 09:00:00'),
(11, 104, 'InTransit', '2026-11-09 18:00:00'),
(12, 104, 'Delivered', '2026-11-17 16:00:00'),
(13, 105, 'PickedUp', '2026-11-11 09:00:00'),
(14, 105, 'InTransit', '2026-11-11 18:00:00'),
(15, 105, 'Delivered', '2026-11-14 16:00:00'),
(16, 106, 'PickedUp', '2026-11-13 09:00:00'),
(17, 106, 'InTransit', '2026-11-13 18:00:00'),
(18, 106, 'Delivered', '2026-11-15 16:00:00'),
(19, 107, 'PickedUp', '2026-11-15 09:00:00'),
(20, 107, 'InTransit', '2026-11-15 18:00:00'),
(21, 107, 'Delivered', '2026-11-25 16:00:00'),
(22, 108, 'PickedUp', '2026-11-19 09:00:00'),
(23, 108, 'InTransit', '2026-11-19 18:00:00'),
(24, 108, 'Delivered', '2026-11-23 16:00:00'),
(25, 109, 'PickedUp', '2026-11-21 09:00:00'),
(26, 109, 'InTransit', '2026-11-21 18:00:00'),
(27, 109, 'Delivered', '2026-11-24 16:00:00'),
(28, 110, 'PickedUp', '2026-11-23 09:00:00'),
(29, 110, 'InTransit', '2026-11-23 18:00:00'),
(30, 110, 'Delivered', '2026-12-02 16:00:00'),
(31, 111, 'PickedUp', '2026-11-26 09:00:00'),
(32, 111, 'InTransit', '2026-11-26 18:00:00'),
(33, 111, 'Delivered', '2026-11-30 16:00:00'),
(34, 112, 'PickedUp', '2026-11-29 09:00:00'),
(35, 112, 'InTransit', '2026-11-29 18:00:00'),
(36, 112, 'Delivered', '2026-12-06 16:00:00'),
(37, 113, 'PickedUp', '2026-12-02 09:00:00'),
(38, 113, 'InTransit', '2026-12-02 18:00:00'),
(39, 113, 'Delivered', '2026-12-06 16:00:00'),
(40, 114, 'PickedUp', '2026-12-06 09:00:00'),
(41, 114, 'InTransit', '2026-12-06 18:00:00'),
(42, 114, 'Delivered', '2026-12-12 16:00:00'),
(43, 115, 'PickedUp', '2026-12-11 09:00:00'),
(44, 115, 'InTransit', '2026-12-11 18:00:00'),
(45, 115, 'Delivered', '2026-12-20 16:00:00'),
(46, 116, 'PickedUp', '2026-12-21 09:00:00'),
(47, 116, 'InTransit', '2026-12-21 18:00:00'),
(48, 117, 'PickedUp', '2026-12-23 09:00:00'),
(49, 117, 'InTransit', '2026-12-23 18:00:00'),
(50, 118, 'PickedUp', '2026-12-24 09:00:00'),
(51, 118, 'InTransit', '2026-12-24 18:00:00');
GO

IF DB_ID('InsuranceDB') IS NULL
    CREATE DATABASE InsuranceDBDay6;
GO
USE InsuranceDBDay6;
GO
DROP TABLE IF EXISTS Claim;
DROP TABLE IF EXISTS Premium;
DROP TABLE IF EXISTS Policy;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Agent;
DROP TABLE IF EXISTS Product;
GO
CREATE TABLE Product (ProductID INT PRIMARY KEY, ProductName VARCHAR(30) NOT NULL UNIQUE);
CREATE TABLE Agent (AgentID INT PRIMARY KEY, AgentName VARCHAR(100) NOT NULL);
CREATE TABLE Customer (CustomerID INT PRIMARY KEY, FullName VARCHAR(100) NOT NULL, DateOfBirth DATE NOT NULL);
CREATE TABLE Policy (
    PolicyID INT PRIMARY KEY,
    PolicyNumber CHAR(13) NOT NULL UNIQUE,
    CustomerID INT NOT NULL REFERENCES Customer(CustomerID),
    ProductID INT NOT NULL REFERENCES Product(ProductID),
    AgentID INT NOT NULL REFERENCES Agent(AgentID),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status VARCHAR(10) NOT NULL CHECK (Status IN ('Active', 'Lapsed')),
    CHECK (EndDate > StartDate)
);
CREATE TABLE Premium (
    PremiumID INT PRIMARY KEY,
    PolicyID INT NOT NULL REFERENCES Policy(PolicyID),
    PaidOn DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0)
);
CREATE TABLE Claim (
    ClaimID INT PRIMARY KEY,
    PolicyID INT NOT NULL REFERENCES Policy(PolicyID),
    ClaimDate DATE NOT NULL,
    ClaimAmount DECIMAL(12,2) NOT NULL CHECK (ClaimAmount >= 0),
    Status VARCHAR(10) NOT NULL CHECK (Status IN ('Pending', 'Approved', 'Settled', 'Rejected'))
);
GO
INSERT INTO Product (ProductID, ProductName) VALUES
(1, 'Motor'),
(2, 'Health'),
(3, 'Home'),
(4, 'Life');
INSERT INTO Agent (AgentID, AgentName) VALUES
(1, 'Arun Kumar'),
(2, 'Priya Raman'),
(3, 'Suresh Babu'),
(4, 'Divya Nair'),
(5, 'Karthik Raja'),
(6, 'Meena Iyer');
INSERT INTO Customer (CustomerID, FullName, DateOfBirth) VALUES
(1, 'Aarav Sharma', '2002-04-10'),
(2, 'Diya Patel', '1998-09-21'),
(3, 'Ishaan Reddy', '1991-01-15'),
(4, 'Ananya Gupta', '1987-06-30'),
(5, 'Vivaan Singh', '1980-11-05'),
(6, 'Saanvi Rao', '1975-03-18'),
(7, 'Aditya Joshi', '1968-08-09'),
(8, 'Kavya Pillai', '1962-12-01'),
(9, 'Rohan Mehta', '1995-07-07'),
(10, 'Nisha Verma', '1984-02-27'),
(11, 'Arjun Nair', '1971-10-13'),
(12, 'Meera Krishnan', '2000-05-25');
INSERT INTO Policy (PolicyID, PolicyNumber, CustomerID, ProductID, AgentID, StartDate, EndDate, Status) VALUES
(1, 'POL-2026-1001', 1, 1, 1, '2026-01-05', '2027-01-04', 'Active'),
(2, 'POL-2026-1002', 1, 2, 1, '2026-03-10', '2027-03-09', 'Active'),
(3, 'POL-2026-1003', 2, 2, 2, '2025-12-30', '2026-12-29', 'Active'),
(4, 'POL-2026-1004', 3, 1, 3, '2026-01-12', '2027-01-11', 'Active'),
(5, 'POL-2026-1005', 3, 3, 3, '2026-02-18', '2027-02-17', 'Active'),
(6, 'POL-2026-1006', 4, 4, 4, '2023-06-15', '2033-06-14', 'Active'),
(7, 'POL-2026-1007', 5, 1, 5, '2025-01-20', '2026-01-19', 'Lapsed'),
(8, 'POL-2026-1008', 5, 2, 2, '2026-01-18', '2027-01-17', 'Active'),
(9, 'POL-2026-1009', 6, 3, 6, '2026-04-22', '2027-04-21', 'Active'),
(10, 'POL-2026-1010', 7, 4, 4, '2022-09-01', '2032-08-31', 'Active'),
(11, 'POL-2026-1011', 8, 2, 2, '2026-05-14', '2027-05-13', 'Active'),
(12, 'POL-2026-1012', 9, 1, 1, '2026-06-02', '2027-06-01', 'Active'),
(13, 'POL-2026-1013', 10, 3, 5, '2026-07-19', '2027-07-18', 'Active'),
(14, 'POL-2026-1014', 11, 2, 3, '2026-08-25', '2027-08-24', 'Active'),
(15, 'POL-2026-1015', 12, 1, 6, '2026-09-09', '2027-09-08', 'Active'),
(16, 'POL-2026-1016', 2, 1, 2, '2026-10-11', '2027-10-10', 'Active'),
(17, 'POL-2026-1017', 6, 4, 4, '2026-11-03', '2036-11-02', 'Active'),
(18, 'POL-2026-1018', 8, 1, 1, '2026-12-01', '2027-11-30', 'Active');
INSERT INTO Premium (PremiumID, PolicyID, PaidOn, Amount) VALUES
(1, 1, '2026-01-05', 8500),
(2, 2, '2026-03-10', 12000),
(3, 3, '2025-12-30', 11000),
(4, 4, '2026-01-12', 9500),
(5, 5, '2026-02-18', 7000),
(6, 6, '2023-06-15', 25000),
(7, 6, '2024-06-15', 25000),
(8, 7, '2025-01-20', 9000),
(9, 8, '2026-01-18', 15000),
(10, 9, '2026-04-22', 6500),
(11, 10, '2022-09-01', 30000),
(12, 10, '2023-09-01', 30000),
(13, 11, '2026-05-14', 22000),
(14, 12, '2026-06-02', 10500),
(15, 13, '2026-07-19', 8000),
(16, 14, '2026-08-25', 18000),
(17, 15, '2026-09-09', 7800),
(18, 16, '2026-10-11', 9200),
(19, 17, '2026-11-03', 20000),
(20, 18, '2026-12-01', 11500);
INSERT INTO Claim (ClaimID, PolicyID, ClaimDate, ClaimAmount, Status) VALUES
(1, 1, '2026-03-02', 4000, 'Settled'),
(2, 4, '2026-04-11', 6200, 'Settled'),
(3, 7, '2025-08-09', 3500, 'Settled'),
(4, 12, '2026-09-15', 5000, 'Approved'),
(5, 2, '2026-06-18', 8000, 'Settled'),
(6, 8, '2026-07-21', 9000, 'Settled'),
(7, 11, '2026-11-10', 14000, 'Pending'),
(8, 5, '2026-05-30', 3000, 'Settled'),
(9, 9, '2026-10-05', 2500, 'Rejected'),
(10, 13, '2026-11-28', 4500, 'Pending'),
(11, 15, '2026-12-03', 7000, 'Rejected'),
(12, 6, '2026-02-14', 10000, 'Settled');
GO

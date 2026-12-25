USE BankBranchDB;
GO

INSERT INTO Branch (BranchName) VALUES
('Anna Nagar'),
('T Nagar'),
('Adyar'),
('Velachery'),
('Tambaram'),
('Porur'),
('Mylapore'),
('Guindy'),
('Ambattur'),
('Chromepet');

INSERT INTO Customer (FullName, Address) VALUES
('Aarav Sharma', '1 Gandhi Street, Anna Nagar, Chennai'),
('Diya Patel', '2 Gandhi Street, T Nagar, Chennai'),
('Ishaan Reddy', '3 Gandhi Street, Adyar, Chennai'),
('Ananya Gupta', '4 Gandhi Street, Velachery, Chennai'),
('Vivaan Singh', '5 Gandhi Street, Tambaram, Chennai'),
('Saanvi Rao', '6 Gandhi Street, Porur, Chennai'),
('Aditya Joshi', '7 Gandhi Street, Mylapore, Chennai'),
('Kavya Pillai', '8 Gandhi Street, Guindy, Chennai'),
('Rohan Mehta', '9 Gandhi Street, Ambattur, Chennai'),
('Nisha Verma', '10 Gandhi Street, Chromepet, Chennai');

INSERT INTO RelationshipManager (ManagerName, BranchID) VALUES
('Arun Kumar', 1),
('Priya Raman', 2),
('Suresh Babu', 3),
('Divya Nair', 4),
('Karthik Raja', 5),
('Meena Iyer', 6),
('Vijay Anand', 7),
('Lakshmi Devi', 8),
('Rahul Menon', 9),
('Sneha Das', 10);

INSERT INTO Account (AccountNumber, AccountType, Balance, OpenedOn, CustomerID, ManagerID) VALUES
('1000000001', 'Savings', 85000, '2026-07-12', 1, 1),
('1000000002', 'Current', 120000, '2026-08-03', 2, 2),
('1000000003', 'Salary', 45000, '2026-09-18', 3, 3),
('1000000004', 'Savings', 230000, '2026-10-05', 4, 4),
('1000000005', 'Savings', 15000, '2026-11-21', 5, 5),
('1000000006', 'Current', -5000, '2026-07-29', 6, 6),
('1000000007', 'Salary', 98000, '2026-12-02', 7, 7),
('1000000008', 'Savings', 62000, '2026-09-30', 8, 8),
('1000000009', 'Current', 410000, '2026-03-15', 9, 9),
('1000000010', 'Savings', 0, '2026-05-20', 10, 10),
('1000000011', 'Current', 76000, '2026-10-27', 1, 1),
('1000000012', 'Savings', 54000, '2026-08-14', 2, 2);

INSERT INTO LastTransaction (AccountID, Description) VALUES
(1, 'Cash deposit'),
(2, 'NEFT transfer'),
(3, 'Salary credit'),
(4, 'UPI payment'),
(5, 'ATM withdrawal'),
(6, 'Cheque payment'),
(7, 'Salary credit'),
(8, 'UPI received'),
(9, 'RTGS transfer'),
(10, 'Account closure request'),
(11, 'Card payment'),
(12, 'Interest credit');
GO

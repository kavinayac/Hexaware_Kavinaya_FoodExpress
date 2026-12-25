IF DB_ID('HospitalDB') IS NULL
    CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

DROP TABLE IF EXISTS Invoice;
DROP TABLE IF EXISTS Billing;
DROP TABLE IF EXISTS Visit;
DROP TABLE IF EXISTS Doctor;
DROP TABLE IF EXISTS Patient;
DROP TABLE IF EXISTS Department;
GO

CREATE TABLE Department (
    DepartmentID   INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Patient (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName  VARCHAR(100) NOT NULL,
    Address   VARCHAR(200) NOT NULL
);

CREATE TABLE Doctor (
    DoctorID     INT IDENTITY(1,1) PRIMARY KEY,
    DoctorName   VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    CONSTRAINT FK_Doctor_Department FOREIGN KEY (DepartmentID)
        REFERENCES Department(DepartmentID)
);

CREATE TABLE Visit (
    VisitID      INT IDENTITY(1,1) PRIMARY KEY,
    PatientID    INT NOT NULL,
    DoctorID     INT NOT NULL,
    VisitDate    DATE NOT NULL,
    Diagnosis    VARCHAR(100) NOT NULL,
    Prescription VARCHAR(300) NULL,
    Status       VARCHAR(10) NOT NULL CONSTRAINT DF_Visit_Status DEFAULT 'Open',
    CONSTRAINT UQ_Visit UNIQUE (PatientID, DoctorID, VisitDate),
    CONSTRAINT CK_Visit_Date
        CHECK (VisitDate >= '2000-01-01' AND VisitDate <= CAST(GETDATE() AS DATE)),
    CONSTRAINT CK_Visit_Status CHECK (Status IN ('Open', 'Closed', 'Cancelled')),
    CONSTRAINT FK_Visit_Patient FOREIGN KEY (PatientID)
        REFERENCES Patient(PatientID),
    CONSTRAINT FK_Visit_Doctor FOREIGN KEY (DoctorID)
        REFERENCES Doctor(DoctorID)
);

CREATE TABLE Billing (
    BillID     INT IDENTITY(1,1) PRIMARY KEY,
    VisitID    INT NOT NULL UNIQUE,
    BillAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_Billing_Amount CHECK (BillAmount >= 0),
    CONSTRAINT FK_Billing_Visit FOREIGN KEY (VisitID)
        REFERENCES Visit(VisitID) ON DELETE CASCADE
);
GO

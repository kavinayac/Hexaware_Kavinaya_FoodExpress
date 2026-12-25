IF DB_ID('HospitalDay10') IS NULL CREATE DATABASE HospitalDay10;
GO
USE HospitalDay10;
GO
DROP TABLE IF EXISTS dbo.admission;
DROP TABLE IF EXISTS dbo.ward;
DROP TABLE IF EXISTS dbo.admission_audit;
GO
CREATE TABLE dbo.ward (
    ward_id INT PRIMARY KEY,
    ward_name NVARCHAR(50) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0)
);
CREATE TABLE dbo.admission (
    admission_id INT IDENTITY PRIMARY KEY,
    ward_id INT NOT NULL REFERENCES dbo.ward,
    patient_name NVARCHAR(100) NOT NULL,
    admitted_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    discharged_at DATETIME2 NULL          -- NULL means the bed is occupied
);

CREATE TABLE dbo.admission_audit (
    audit_id INT IDENTITY PRIMARY KEY,
    admission_id INT NOT NULL,
    action VARCHAR(6) NOT NULL,
    patient_name NVARCHAR(100) NOT NULL,
    old_ward_id INT NULL,
    new_ward_id INT NULL,
    old_discharged_at DATETIME2 NULL,
    new_discharged_at DATETIME2 NULL,
    changed_by NVARCHAR(128) NOT NULL,
    changed_at DATETIME2 NOT NULL
) WITH (LEDGER = ON (APPEND_ONLY = ON));
INSERT dbo.ward VALUES (1,N'ICU',2), (2,N'General',5), (3,N'Maternity',3);
GO

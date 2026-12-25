USE HospitalDB;
GO

-- INSERT
INSERT INTO Patient (FullName, Address, insurance_id)
VALUES ('Harini Suresh', '13 Main Road, Adyar, Chennai', 'INS-1013');
SELECT * FROM Patient WHERE FullName LIKE 'Harini%';

-- UPDATE (before and after)
SELECT * FROM Visit WHERE VisitID = 1;
UPDATE Visit SET Status = 'Closed' WHERE VisitID = 1;
SELECT * FROM Visit WHERE VisitID = 1;

-- DELETE a cancelled visit (its invoice goes by cascade)
UPDATE Visit SET Status = 'Cancelled' WHERE VisitID = 14;
SELECT * FROM Visit WHERE VisitID = 14;
SELECT * FROM Invoice WHERE VisitID = 14;
DELETE FROM Visit WHERE VisitID = 14 AND Status = 'Cancelled';
SELECT * FROM Visit WHERE VisitID = 14;
SELECT * FROM Invoice WHERE VisitID = 14;
GO

-- Patients who visited in November 2026
SELECT DISTINCT p.PatientID, p.FullName, v.VisitDate
FROM Patient p
JOIN Visit v ON v.PatientID = p.PatientID
WHERE v.VisitDate >= '2026-11-01' AND v.VisitDate < '2026-12-01';

-- Doctors of a department
SELECT d.DoctorName, dp.DepartmentName
FROM Doctor d
JOIN Department dp ON dp.DepartmentID = d.DepartmentID
WHERE dp.DepartmentName LIKE 'Cardio%';

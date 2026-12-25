USE HospitalDB;
GO

INSERT INTO Department (DepartmentName) VALUES
('Cardiology'),
('Neurology'),
('Orthopaedics'),
('Paediatrics'),
('Dermatology'),
('Oncology'),
('ENT'),
('General Medicine'),
('Gastroenterology'),
('Pulmonology');

INSERT INTO Patient (FullName, Address) VALUES
('Aarav Sharma', '1 Main Road, Anna Nagar, Chennai'),
('Diya Patel', '2 Main Road, T Nagar, Chennai'),
('Ishaan Reddy', '3 Main Road, Adyar, Chennai'),
('Ananya Gupta', '4 Main Road, Velachery, Chennai'),
('Vivaan Singh', '5 Main Road, Tambaram, Chennai'),
('Saanvi Rao', '6 Main Road, Porur, Chennai'),
('Aditya Joshi', '7 Main Road, Mylapore, Chennai'),
('Kavya Pillai', '8 Main Road, Guindy, Chennai'),
('Rohan Mehta', '9 Main Road, Ambattur, Chennai'),
('Nisha Verma', '10 Main Road, Chromepet, Chennai'),
('Arjun Nair', '11 Main Road, Perungudi, Chennai'),
('Meera Krishnan', '12 Main Road, Egmore, Chennai');

INSERT INTO Doctor (DoctorName, DepartmentID) VALUES
('Dr. Anil Kumar', 1),
('Dr. Revathi Sen', 2),
('Dr. Mohan Das', 3),
('Dr. Farah Ali', 4),
('Dr. Joseph Mathew', 5),
('Dr. Kiran Shah', 6),
('Dr. Latha Menon', 7),
('Dr. Sanjay Rao', 8),
('Dr. Neha Kapoor', 9),
('Dr. Imran Khan', 10),
('Dr. Pooja Iyer', 1),
('Dr. Ramesh Babu', 8);

-- Status is left out, so every visit starts as 'Open'
INSERT INTO Visit (PatientID, DoctorID, VisitDate, Diagnosis, Prescription) VALUES
(1, 1, '2026-10-05', 'Hypertension', 'Amlodipine 5 mg'),
(2, 2, '2026-10-18', 'Migraine', 'Sumatriptan'),
(3, 3, '2026-11-02', 'Fracture', 'Cast and painkillers'),
(4, 4, '2026-11-07', 'Viral Fever', 'Paracetamol'),
(5, 5, '2026-11-12', 'Eczema', 'Moisturiser cream'),
(6, 6, '2026-11-19', 'Anaemia', 'Iron tablets'),
(7, 7, '2026-11-23', 'Sinusitis', 'Nasal spray'),
(8, 8, '2026-11-28', 'Diabetes', 'Metformin'),
(9, 9, '2026-12-01', 'Gastritis', 'Antacid'),
(10, 10, '2026-12-04', 'Asthma', 'Inhaler'),
(11, 11, '2026-12-09', 'Hypertension', 'Telmisartan'),
(12, 12, '2026-12-12', 'Viral Fever', 'Paracetamol'),
(1, 8, '2026-12-15', 'Diabetes', 'Metformin'),
(2, 2, '2026-12-18', 'Migraine', 'Follow-up review');

INSERT INTO Billing (VisitID, BillAmount) VALUES
(1, 800),
(2, 900),
(3, 4500),
(4, 500),
(5, 700),
(6, 1200),
(7, 650),
(8, 600),
(9, 750),
(10, 1100),
(11, 850),
(12, 450),
(13, 600),
(14, 400);
GO

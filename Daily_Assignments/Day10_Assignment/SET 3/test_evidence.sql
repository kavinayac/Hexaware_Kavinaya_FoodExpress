USE HospitalDay10;
GO
PRINT 'Test 1: valid admissions, ICU becomes full (2 of 2)';
INSERT dbo.admission (ward_id, patient_name) VALUES (1,N'Anu'), (1,N'Bala'), (2,N'Charu'), (2,N'Dev');
SELECT ward_id, COUNT(*) AS occupied FROM dbo.admission
WHERE discharged_at IS NULL GROUP BY ward_id;
GO
PRINT 'Test 2: single admission to the full ICU (expect error 50001)';
BEGIN TRY
    INSERT dbo.admission (ward_id, patient_name) VALUES (1,N'Esha');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
GO
PRINT 'Test 3: multi-row insert, only the ICU row exceeds capacity (all rejected)';
BEGIN TRY
    INSERT dbo.admission (ward_id, patient_name) VALUES (2,N'Farah'), (3,N'Gita'), (1,N'Hari');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
SELECT * FROM dbo.admission;                       -- still 4 rows
GO
PRINT 'Test 4: discharge, delete, then admit to the freed ICU bed';
UPDATE dbo.admission SET discharged_at = SYSDATETIME() WHERE patient_name = N'Anu';
DELETE dbo.admission WHERE patient_name = N'Dev';
INSERT dbo.admission (ward_id, patient_name) VALUES (1,N'Esha');
SELECT * FROM dbo.admission;
SELECT * FROM dbo.admission_audit ORDER BY audit_id;   -- 7 rows: 5 INSERT, 1 UPDATE, 1 DELETE
GO

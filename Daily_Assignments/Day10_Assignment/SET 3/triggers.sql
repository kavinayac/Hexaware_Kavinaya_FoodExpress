USE HospitalDay10;
GO
-- 1. Block admissions (and transfers) that would exceed ward capacity
CREATE OR ALTER TRIGGER dbo.trg_admission_capacity
ON dbo.admission
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @message NVARCHAR(400);

    SELECT TOP (1) @message = CONCAT(N'Admission blocked: ward ', w.ward_name,
            N' is full (capacity ', w.capacity, N'). No rows were saved.')
    FROM dbo.ward w WITH (UPDLOCK, HOLDLOCK)
    WHERE w.ward_id IN (SELECT ward_id FROM inserted WHERE discharged_at IS NULL)
      AND (SELECT COUNT(*) FROM dbo.admission a WITH (READCOMMITTEDLOCK)
           WHERE a.ward_id = w.ward_id AND a.discharged_at IS NULL) > w.capacity;

    IF @message IS NOT NULL
        THROW 50001, @message, 1;
END;
GO
-- 2. Audit inserts, updates and deletes (set-based)
CREATE OR ALTER TRIGGER dbo.trg_admission_audit
ON dbo.admission
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.admission_audit (admission_id, action, patient_name, old_ward_id, new_ward_id,
                                old_discharged_at, new_discharged_at, changed_by, changed_at)
    SELECT COALESCE(i.admission_id, d.admission_id),
           CASE WHEN d.admission_id IS NULL THEN 'INSERT'
                WHEN i.admission_id IS NULL THEN 'DELETE'
                ELSE 'UPDATE' END,
           COALESCE(i.patient_name, d.patient_name),
           d.ward_id, i.ward_id, d.discharged_at, i.discharged_at,
           ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.admission_id = i.admission_id;
END;
GO

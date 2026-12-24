USE InsuranceDay9;
GO
CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount
    (@base_premium DECIMAL(10,2), @no_claim_years INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    RETURN CAST(@base_premium * CASE
        WHEN @no_claim_years >= 3 THEN 0.70
        WHEN @no_claim_years = 2 THEN 0.80
        WHEN @no_claim_years = 1 THEN 0.90
        ELSE 1.00 END AS DECIMAL(10,2));
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_NextNoClaimYears (@policy_id INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT CASE WHEN EXISTS (
                SELECT 1 FROM dbo.Claims c
                WHERE c.policy_id = p.policy_id AND c.status = 'Approved'
                  AND c.claim_date >= DATEADD(YEAR, -1, CAST(GETDATE() AS DATE)))
            THEN 0 ELSE p.no_claim_years + 1 END
            FROM dbo.Policies p WHERE p.policy_id = @policy_id);
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes (@agent_id INT)
RETURNS TABLE
AS
RETURN
    SELECT p.policy_id, c.customer_name, p.renewal_date, p.current_premium,
           dbo.fn_PremiumWithNoClaimDiscount(p.base_premium,
               dbo.fn_NextNoClaimYears(p.policy_id)) AS quoted_premium,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.Claims x
                             WHERE x.policy_id = p.policy_id AND x.status = 'Pending')
                THEN 'Blocked: pending claim' ELSE 'Eligible' END AS eligibility
    FROM dbo.Policies p
    JOIN dbo.Customers c ON c.customer_id = p.customer_id
    WHERE p.agent_id = @agent_id AND p.status = 'Active'
      AND p.renewal_date <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO
CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @policy_id INT,
    @new_premium DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @new_premium = NULL;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @status VARCHAR(20), @old DECIMAL(10,2), @base DECIMAL(10,2),
                @renewal DATE, @years INT;
        SELECT @status = status, @old = current_premium, @base = base_premium,
               @renewal = renewal_date
        FROM dbo.Policies WITH (UPDLOCK, HOLDLOCK)
        WHERE policy_id = @policy_id;

        IF @status IS NULL OR @status <> 'Active'
            THROW 50001, 'Policy not found or not active.', 1;
        IF @renewal > DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
            THROW 50002, 'Policy is not yet due for renewal.', 1;
        IF EXISTS (SELECT 1 FROM dbo.Claims WITH (HOLDLOCK)
                   WHERE policy_id = @policy_id AND status = 'Pending')
            THROW 50003, 'Policy has a pending claim.', 1;

        SET @years = dbo.fn_NextNoClaimYears(@policy_id);
        SET @new_premium = dbo.fn_PremiumWithNoClaimDiscount(@base, @years);

        UPDATE dbo.Policies
        SET current_premium = @new_premium, no_claim_years = @years,
            premium_due_date = renewal_date, premium_paid = 0,
            renewal_date = DATEADD(YEAR, 1, renewal_date)
        WHERE policy_id = @policy_id;

        INSERT dbo.PolicyAudit (policy_id, action, old_status, new_status, old_premium, new_premium)
        VALUES (@policy_id, 'Renewal', @status, @status, @old, @new_premium);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @new_premium = NULL;
        THROW;
    END CATCH
END;
GO
SELECT * FROM dbo.fn_AgentRenewalQuotes(1);
GO
DECLARE @p DECIMAL(10,2);
EXEC dbo.usp_RenewPolicy 101, @p OUTPUT;
SELECT @p AS new_premium;
GO
DECLARE @p DECIMAL(10,2);
BEGIN TRY
    EXEC dbo.usp_RenewPolicy 102, @p OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_number, ERROR_MESSAGE() AS error_message;
END CATCH;
SELECT * FROM dbo.PolicyAudit;
GO

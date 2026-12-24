USE InsuranceDay9;
GO
CREATE OR ALTER VIEW dbo.vw_policy_due AS
SELECT p.policy_id, p.renewal_date, p.current_premium,
       c.customer_id, c.customer_name, c.city, c.email, p.agent_id
FROM dbo.Policies p
JOIN dbo.Customers c ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
  AND p.renewal_date BETWEEN CAST(GETDATE() AS DATE)
                         AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO
SELECT * FROM dbo.vw_policy_due ORDER BY renewal_date;   
GO

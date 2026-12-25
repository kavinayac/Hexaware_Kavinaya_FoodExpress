USE RetailDay10;
GO
-- 1. Audit every real price change (set-based, multi-row safe)
CREATE OR ALTER TRIGGER dbo.trg_product_price_audit
ON dbo.product_price
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.price_audit (product_id, old_price, new_price, changed_by, changed_at)
    SELECT i.product_id, d.price, i.price, ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted i
    JOIN deleted d ON d.product_id = i.product_id
    WHERE i.price <> d.price;
END;
GO
-- 2. Reject prices below cost and log the attempt.
-- No error or ROLLBACK is raised, because that would also undo the log.
CREATE OR ALTER TRIGGER dbo.trg_product_price_guard
ON dbo.product_price
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Old and new rows are matched on the key, so the key must not change
    IF UPDATE(product_id)
        THROW 50001, 'product_id cannot be updated.', 1;

    INSERT dbo.price_rejected (product_id, old_price, attempted_price, cost_price, attempted_by, attempted_at)
    SELECT i.product_id, d.price, i.price, i.cost_price, ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted i
    JOIN deleted d ON d.product_id = i.product_id
    WHERE i.price < i.cost_price;

    IF @@ROWCOUNT > 0
        PRINT 'One or more rows rejected: price below cost. See price_rejected.';

    -- Apply only valid rows; this fires the AFTER trigger
    UPDATE p
    SET product_name = i.product_name, cost_price = i.cost_price, price = i.price
    FROM dbo.product_price p
    JOIN inserted i ON i.product_id = p.product_id
    WHERE i.price >= i.cost_price;
END;
GO
-- The same rule for new products
CREATE OR ALTER TRIGGER dbo.trg_product_price_insert_guard
ON dbo.product_price
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.price_rejected (product_id, old_price, attempted_price, cost_price, attempted_by, attempted_at)
    SELECT product_id, NULL, price, cost_price, ORIGINAL_LOGIN(), SYSUTCDATETIME()
    FROM inserted
    WHERE price < cost_price;

    INSERT dbo.product_price (product_id, product_name, cost_price, price)
    SELECT product_id, product_name, cost_price, price
    FROM inserted
    WHERE price >= cost_price;
END;
GO

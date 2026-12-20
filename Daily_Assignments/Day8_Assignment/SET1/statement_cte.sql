USE BankFundsDB;


SET @statement_account_id = 101;
SET @month_start = '2026-12-01';
SET @month_end = '2027-01-01';
SET @opening_balance = 10000.00;

WITH monthly_transactions AS (
    SELECT
        transaction_id,
        account_id,
        transaction_type,
        amount,
        description,
        transaction_time,
        CASE
            WHEN transaction_type = 'TRANSFER_CREDIT' THEN amount
            WHEN transaction_type IN ('TRANSFER_DEBIT', 'TRANSFER_FEE') THEN -amount
            ELSE 0
        END AS signed_amount
    FROM transaction_ledger
    WHERE account_id = @statement_account_id
      AND transaction_time >= @month_start
      AND transaction_time < @month_end
),
running_statement AS (
    SELECT
        transaction_id,
        account_id,
        transaction_type,
        amount,
        description,
        transaction_time,
        signed_amount,
        @opening_balance
          + SUM(signed_amount) OVER (
                PARTITION BY account_id
                ORDER BY transaction_time, transaction_id
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS closing_balance,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY transaction_time, transaction_id
        ) AS row_num
    FROM monthly_transactions
)
SELECT
    row_num AS statement_row,
    transaction_id,
    DATE_FORMAT(transaction_time, '%Y-%m-%d %H:%i:%s') AS transaction_date,
    transaction_type,
    description,
    amount,
    closing_balance,
    LAG(closing_balance, 1, @opening_balance) OVER (
        PARTITION BY account_id
        ORDER BY transaction_time, transaction_id
    ) AS previous_balance
FROM running_statement
ORDER BY transaction_time, transaction_id;

CREATE DATABASE IF NOT EXISTS BankFundsDB;
USE BankFundsDB;

DROP PROCEDURE IF EXISTS transfer_funds;
DROP TABLE IF EXISTS transaction_ledger;
DROP TABLE IF EXISTS accounts;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL,
    account_status ENUM('ACTIVE', 'BLOCKED', 'CLOSED') NOT NULL DEFAULT 'ACTIVE',
    CHECK (balance >= 0)
) ENGINE=InnoDB;

CREATE TABLE transaction_ledger (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_type ENUM('TRANSFER_DEBIT', 'TRANSFER_CREDIT', 'TRANSFER_FEE') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    description VARCHAR(255),
    transaction_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

INSERT INTO accounts (account_id, account_holder, balance, account_status)
VALUES
(101, 'Arun', 10000.00, 'ACTIVE'),
(102, 'Bala', 5000.00, 'ACTIVE');

DELIMITER $$

CREATE PROCEDURE transfer_funds(
    IN p_from_account INT,
    IN p_to_account INT,
    IN p_amount DECIMAL(12,2),
    IN p_force_failure BOOLEAN
)
BEGIN
    DECLARE v_from_balance DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(10);
    DECLARE v_to_status VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transfer amount must be greater than zero';
    END IF;

    IF p_from_account = p_to_account THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Source and destination accounts must differ';
    END IF;

    START TRANSACTION;

    SELECT balance, account_status
      INTO v_from_balance, v_from_status
      FROM accounts
     WHERE account_id = p_from_account
     FOR UPDATE;

    SELECT account_status
      INTO v_to_status
      FROM accounts
     WHERE account_id = p_to_account
     FOR UPDATE;

    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Both accounts must be ACTIVE';
    END IF;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE accounts
       SET balance = balance - p_amount
     WHERE account_id = p_from_account;

    INSERT INTO transaction_ledger
        (account_id, transaction_type, amount, description)
    VALUES
        (p_from_account, 'TRANSFER_DEBIT', p_amount, 'Funds transfer debit');

    IF p_force_failure = TRUE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'DEMO FAILURE: forced after debit';
    END IF;

    UPDATE accounts
       SET balance = balance + p_amount
     WHERE account_id = p_to_account;

    INSERT INTO transaction_ledger
        (account_id, transaction_type, amount, description)
    VALUES
        (p_to_account, 'TRANSFER_CREDIT', p_amount, 'Funds transfer credit');

    COMMIT;
END$$

DELIMITER ;

CALL transfer_funds(101, 102, 1000.00, FALSE);

SELECT account_id, account_holder, balance, account_status
FROM accounts
ORDER BY account_id;

CALL transfer_funds(101, 102, 500.00, TRUE);

SELECT account_id, account_holder, balance
FROM accounts
ORDER BY account_id;

SELECT transaction_id, account_id, transaction_type, amount, description
FROM transaction_ledger
ORDER BY transaction_id;

DROP PROCEDURE IF EXISTS transfer_with_fee_savepoint;

DELIMITER $$

CREATE PROCEDURE transfer_with_fee_savepoint(
    IN p_from_account INT,
    IN p_to_account INT,
    IN p_amount DECIMAL(12,2),
    IN p_fee DECIMAL(12,2)
)
BEGIN
    DECLARE v_balance DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(10);
    DECLARE v_to_status VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT balance, account_status
      INTO v_balance, v_from_status
      FROM accounts
     WHERE account_id = p_from_account
     FOR UPDATE;

    SELECT account_status
      INTO v_to_status
      FROM accounts
     WHERE account_id = p_to_account
     FOR UPDATE;

    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Both accounts must be ACTIVE';
    END IF;

    IF p_amount <= 0 OR p_fee < 0 OR v_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid amount, fee, or insufficient balance';
    END IF;

    UPDATE accounts
       SET balance = balance - p_amount
     WHERE account_id = p_from_account;

    UPDATE accounts
       SET balance = balance + p_amount
     WHERE account_id = p_to_account;

    INSERT INTO transaction_ledger
        (account_id, transaction_type, amount, description)
    VALUES
        (p_from_account, 'TRANSFER_DEBIT', p_amount, 'Transfer with fee savepoint');

    INSERT INTO transaction_ledger
        (account_id, transaction_type, amount, description)
    VALUES
        (p_to_account, 'TRANSFER_CREDIT', p_amount, 'Transfer with fee savepoint');

    SAVEPOINT before_fee;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK TO SAVEPOINT before_fee;
        END;

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'DEMO FEE FAILURE: fee step rolled back';
    END;

    RELEASE SAVEPOINT before_fee;
    COMMIT;
END$$

DELIMITER ;

CALL transfer_with_fee_savepoint(101, 102, 200.00, 10.00);

SELECT account_id, account_holder, balance
FROM accounts
ORDER BY account_id;

SELECT transaction_id, account_id, transaction_type, amount, description
FROM transaction_ledger
ORDER BY transaction_id;

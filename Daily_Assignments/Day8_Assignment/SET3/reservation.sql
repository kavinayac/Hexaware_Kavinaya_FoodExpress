CREATE DATABASE IF NOT EXISTS RetailInventoryDB;
USE RetailInventoryDB;

DROP PROCEDURE IF EXISTS reserve_order;
DROP TABLE IF EXISTS order_lines;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    stock_quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CHECK (stock_quantity >= 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('RESERVED', 'PAYMENT_FAILED', 'CONFIRMED') NOT NULL DEFAULT 'RESERVED',
    total_amount DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE order_lines (
    order_line_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    CHECK (quantity > 0)
) ENGINE=InnoDB;

INSERT INTO categories VALUES
(1, 'Electronics'),
(2, 'Home Appliances'),
(3, 'Books');

INSERT INTO customers VALUES
(101, 'Arun'),
(102, 'Bala'),
(103, 'Charan');

INSERT INTO products VALUES
(1001, 'Wireless Mouse', 1, 20, 650.00),
(1002, 'Keyboard', 1, 8, 1200.00),
(1003, 'Headphones', 1, 5, 1800.00),
(2001, 'Mixer Grinder', 2, 12, 3500.00),
(2002, 'Electric Kettle', 2, 4, 1400.00),
(3001, 'SQL Handbook', 3, 30, 550.00),
(3002, 'Python Basics', 3, 15, 700.00);

DELIMITER $$

CREATE PROCEDURE reserve_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_order_id BIGINT;
    DECLARE v_total DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order quantity must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT stock_quantity, unit_price
      INTO v_stock, v_price
      FROM products
     WHERE product_id = p_product_id
     FOR UPDATE;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock; order reservation cancelled';
    END IF;

    SET v_total = v_price * p_quantity;

    UPDATE products
       SET stock_quantity = stock_quantity - p_quantity
     WHERE product_id = p_product_id
       AND stock_quantity >= p_quantity;

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock reservation failed';
    END IF;

    INSERT INTO orders (customer_id, total_amount, order_status)
    VALUES (p_customer_id, v_total, 'RESERVED');

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_lines
        (order_id, product_id, quantity, unit_price, line_total)
    VALUES
        (v_order_id, p_product_id, p_quantity, v_price, v_total);

    COMMIT;
END$$

DELIMITER ;

CALL reserve_order(101, 1001, 2);

SELECT product_id, product_name, stock_quantity
FROM products
ORDER BY product_id;

SELECT * FROM orders ORDER BY order_id;
SELECT * FROM order_lines ORDER BY order_line_id;

CALL reserve_order(102, 1003, 100);

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id = 1003;

SELECT * FROM orders ORDER BY order_id;
SELECT * FROM order_lines ORDER BY order_line_id;

START TRANSACTION;

SELECT stock_quantity
FROM products
WHERE product_id = 1002
FOR UPDATE;

UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 1002
  AND stock_quantity >= 1;

INSERT INTO orders (customer_id, total_amount, order_status)
VALUES (103, 1200.00, 'RESERVED');

SET @rollback_order_id = LAST_INSERT_ID();

INSERT INTO order_lines
    (order_id, product_id, quantity, unit_price, line_total)
VALUES
    (@rollback_order_id, 1002, 1, 1200.00, 1200.00);

ROLLBACK;

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id = 1002;

SELECT * FROM orders
WHERE order_id = @rollback_order_id;

SELECT * FROM order_lines
WHERE order_id = @rollback_order_id;

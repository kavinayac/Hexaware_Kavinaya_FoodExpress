CREATE DATABASE IF NOT EXISTS AirlineBookingDB;
USE AirlineBookingDB;

DROP PROCEDURE IF EXISTS book_seat;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS passengers;
DROP TABLE IF EXISTS flights;

CREATE TABLE flights (
    flight_id INT PRIMARY KEY,
    flight_number VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY,
    passenger_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE seats (
    seat_id INT PRIMARY KEY,
    flight_id INT NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    seat_status ENUM('AVAILABLE', 'BOOKED') NOT NULL DEFAULT 'AVAILABLE',
    UNIQUE KEY uq_flight_seat (flight_id, seat_number),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
) ENGINE=InnoDB;

CREATE TABLE bookings (
    booking_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT NOT NULL,
    seat_id INT NOT NULL,
    passenger_id INT NOT NULL,
    fare DECIMAL(10,2) NOT NULL,
    booking_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_booked_seat (seat_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id),
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id)
) ENGINE=InnoDB;

INSERT INTO flights VALUES (1, 'AI101'), (2, 'AI202');
INSERT INTO passengers VALUES
(101, 'Anu'),
(102, 'Bala'),
(103, 'Charan'),
(104, 'Divya'),
(105, 'Ezhil');

INSERT INTO seats (seat_id, flight_id, seat_number, seat_status) VALUES
(1001, 1, '12A', 'AVAILABLE'),
(1002, 1, '12B', 'AVAILABLE'),
(1003, 1, '12C', 'AVAILABLE'),
(2001, 2, '10A', 'AVAILABLE');

DELIMITER $$

CREATE PROCEDURE book_seat(
    IN p_flight_id INT,
    IN p_seat_id INT,
    IN p_passenger_id INT,
    IN p_fare DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_flight_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_fare <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fare must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT seat_status, flight_id
      INTO v_status, v_flight_id
      FROM seats
     WHERE seat_id = p_seat_id
     FOR UPDATE;

    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seat is not available';
    END IF;

    IF v_flight_id <> p_flight_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seat does not belong to the requested flight';
    END IF;

    UPDATE seats
       SET seat_status = 'BOOKED'
     WHERE seat_id = p_seat_id
       AND seat_status = 'AVAILABLE';

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seat could not be reserved';
    END IF;

    INSERT INTO bookings (flight_id, seat_id, passenger_id, fare)
    VALUES (p_flight_id, p_seat_id, p_passenger_id, p_fare);

    COMMIT;
END$$

DELIMITER ;

CALL book_seat(1, 1001, 101, 4500.00);

SELECT * FROM seats ORDER BY seat_id;
SELECT * FROM bookings ORDER BY booking_id;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT seat_status
FROM seats
WHERE seat_id = 1002
FOR UPDATE;
UPDATE seats
SET seat_status = 'BOOKED'
WHERE seat_id = 1002
  AND seat_status = 'AVAILABLE';
INSERT INTO bookings (flight_id, seat_id, passenger_id, fare)
SELECT 1, 1002, 102, 4700.00
WHERE ROW_COUNT() = 1;
COMMIT;

SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT seat_status
FROM seats
WHERE seat_id = 1003
FOR UPDATE;
UPDATE seats
SET seat_status = 'BOOKED'
WHERE seat_id = 1003
  AND seat_status = 'AVAILABLE';
INSERT INTO bookings (flight_id, seat_id, passenger_id, fare)
SELECT 1, 1003, 103, 4800.00
WHERE ROW_COUNT() = 1;
COMMIT;

SELECT s.flight_id, s.seat_number, s.seat_status,
       b.booking_id, b.passenger_id, b.fare
FROM seats s
LEFT JOIN bookings b ON s.seat_id = b.seat_id
ORDER BY s.flight_id, s.seat_number;

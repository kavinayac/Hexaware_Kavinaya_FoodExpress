IF DB_ID('AirlineDB') IS NULL CREATE DATABASE AirlineDB;
GO
USE AirlineDB;
GO
DROP PROCEDURE IF EXISTS dbo.usp_BookSeat;
DROP PROCEDURE IF EXISTS dbo.usp_BookSeat_Demo;
DROP TABLE IF EXISTS dbo.Booking;
DROP TABLE IF EXISTS dbo.Seat;
GO
CREATE TABLE dbo.Seat (
    flight_no VARCHAR(10) NOT NULL,
    seat_no   VARCHAR(4)  NOT NULL,
    status    VARCHAR(10) NOT NULL CHECK (status IN ('Available','Booked')),
    PRIMARY KEY (flight_no, seat_no)
);
CREATE TABLE dbo.Booking (
    booking_id INT IDENTITY(1,1) PRIMARY KEY,
    flight_no  VARCHAR(10)   NOT NULL,
    seat_no    VARCHAR(4)    NOT NULL,
    passenger  VARCHAR(50)   NOT NULL,
    fare       DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (flight_no, seat_no) REFERENCES dbo.Seat(flight_no, seat_no)
);
INSERT INTO dbo.Seat VALUES
 ('AI101','1A','Booked'),('AI101','1B','Booked'),('AI101','1C','Booked'),('AI101','1D','Booked'),
 ('AI101','2A','Available'),
 ('AI202','1A','Booked'),('AI202','1B','Booked'),('AI202','1C','Booked'),('AI202','1D','Booked'),
 ('DEMO1','5A','Available');
INSERT INTO dbo.Booking (flight_no, seat_no, passenger, fare) VALUES
 ('AI101','1A','Anitha',6500),('AI101','1B','Bala',5500),('AI101','1C','Charles',5500),('AI101','1D','Deepa',4000),
 ('AI202','1A','Farook',8000),('AI202','1B','Gita',8000),('AI202','1C','Hari',6000),('AI202','1D','Isha',5000);
GO

-- Task 1: safe booking transaction
CREATE PROCEDURE dbo.usp_BookSeat
    @flight VARCHAR(10), @seat VARCHAR(4), @passenger VARCHAR(50), @fare DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @status VARCHAR(10);
        SELECT @status = status FROM dbo.Seat WITH (UPDLOCK, HOLDLOCK)
        WHERE flight_no = @flight AND seat_no = @seat;

        IF @status IS NULL THROW 50001, 'Seat does not exist.', 1;
        IF @status <> 'Available' THROW 50002, 'Seat is already booked.', 1;

        INSERT INTO dbo.Booking (flight_no, seat_no, passenger, fare)
        VALUES (@flight, @seat, @passenger, @fare);
        UPDATE dbo.Seat SET status = 'Booked' WHERE flight_no = @flight AND seat_no = @seat;

        COMMIT TRAN;
        PRINT CONCAT('Seat booked for ', @passenger);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Task 2: demo version with a plain SELECT, so the isolation level decides the outcome
CREATE PROCEDURE dbo.usp_BookSeat_Demo
    @passenger VARCHAR(50), @serializable BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @serializable = 1 SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    ELSE SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    BEGIN TRY
        BEGIN TRAN;
        IF NOT EXISTS (SELECT 1 FROM dbo.Seat
                       WHERE flight_no = 'DEMO1' AND seat_no = '5A' AND status = 'Available')
            THROW 50002, 'Seat is already booked.', 1;

        WAITFOR DELAY '00:00:10';   -- time to start the second session

        INSERT INTO dbo.Booking (flight_no, seat_no, passenger, fare)
        VALUES ('DEMO1', '5A', @passenger, 5000);
        UPDATE dbo.Seat SET status = 'Booked' WHERE flight_no = 'DEMO1' AND seat_no = '5A';

        COMMIT TRAN;
        PRINT CONCAT('Seat booked for ', @passenger);
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Test of Task 1
EXEC dbo.usp_BookSeat 'AI101', '2A', 'Kumar', 4500;
BEGIN TRY EXEC dbo.usp_BookSeat 'AI101', '2A', 'Latha', 4500; END TRY
BEGIN CATCH PRINT CONCAT('Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE()); END CATCH;
GO


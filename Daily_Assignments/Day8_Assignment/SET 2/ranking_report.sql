
USE AirlineDB;
GO
-- Task 3: RANK and DENSE_RANK
SELECT flight_no, passenger, fare,
       RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_dense_rank
FROM dbo.Booking
WHERE flight_no IN ('AI101','AI202')
ORDER BY flight_no, fare DESC, passenger;

-- Task 4: CTE with running total of revenue per flight
WITH FareReport AS (
    SELECT booking_id, flight_no, passenger, fare,
           RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_rank,
           DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_dense_rank
    FROM dbo.Booking
    WHERE flight_no IN ('AI101','AI202')
)
SELECT flight_no, passenger, fare, fare_rank, fare_dense_rank,
       SUM(fare) OVER (PARTITION BY flight_no ORDER BY fare DESC, booking_id
                       ROWS UNBOUNDED PRECEDING) AS running_revenue
FROM FareReport
ORDER BY flight_no, fare DESC, booking_id;
GO

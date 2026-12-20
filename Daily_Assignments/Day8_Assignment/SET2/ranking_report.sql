USE AirlineBookingDB;

SELECT
    f.flight_number,
    b.passenger_id,
    p.passenger_name,
    b.fare,
    RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS fare_rank,
    DENSE_RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS dense_fare_rank
FROM bookings b
JOIN flights f ON b.flight_id = f.flight_id
JOIN passengers p ON b.passenger_id = p.passenger_id
ORDER BY b.flight_id, b.fare DESC, p.passenger_name;

WITH passenger_fares AS (
    SELECT
        b.booking_id,
        b.flight_id,
        f.flight_number,
        b.passenger_id,
        p.passenger_name,
        b.fare,
        b.booking_time
    FROM bookings b
    JOIN flights f ON b.flight_id = f.flight_id
    JOIN passengers p ON b.passenger_id = p.passenger_id
),
ranked_revenue AS (
    SELECT
        booking_id,
        flight_id,
        flight_number,
        passenger_id,
        passenger_name,
        fare,
        booking_time,
        RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS fare_rank,
        DENSE_RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS dense_fare_rank,
        SUM(fare) OVER (
            PARTITION BY flight_id
            ORDER BY booking_time, booking_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_revenue
    FROM passenger_fares
)
SELECT
    flight_number,
    passenger_id,
    passenger_name,
    fare,
    fare_rank,
    dense_fare_rank,
    running_revenue
FROM ranked_revenue
ORDER BY flight_id, fare DESC, passenger_name;

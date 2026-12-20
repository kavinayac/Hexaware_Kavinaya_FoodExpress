const { MongoClient } = require("mongodb");

const uri = "mongodb://127.0.0.1:27017/?replicaSet=rs0";
const client = new MongoClient(uri);

async function bookSeat(flightId, seatNumber, passengerId, fare) {
  if (fare <= 0) {
    throw new Error("Fare must be greater than zero");
  }

  const session = client.startSession();

  try {
    let bookingResult;

    await session.withTransaction(async () => {
      const db = client.db("AirlineBookingDB");
      const seats = db.collection("seats");
      const bookings = db.collection("bookings");

      const seat = await seats.findOne(
        { flight_id: flightId, seat_number: seatNumber },
        { session }
      );

      if (!seat) {
        throw new Error("Seat not found");
      }

      if (seat.seat_status !== "AVAILABLE") {
        throw new Error("Seat is not available");
      }

      const seatUpdate = await seats.updateOne(
        {
          _id: seat._id,
          seat_status: "AVAILABLE"
        },
        {
          $set: {
            seat_status: "BOOKED",
            passenger_id: passengerId,
            booked_at: new Date()
          }
        },
        { session }
      );

      if (seatUpdate.modifiedCount !== 1) {
        throw new Error("Seat reservation failed");
      }

      const booking = {
        flight_id: flightId,
        seat_id: seat._id,
        seat_number: seatNumber,
        passenger_id: passengerId,
        fare,
        booking_time: new Date()
      };

      const inserted = await bookings.insertOne(booking, { session });

      bookingResult = {
        status: "BOOKED",
        booking_id: inserted.insertedId,
        flight_id: flightId,
        seat_number: seatNumber,
        passenger_id: passengerId,
        fare
      };
    }, {
      readConcern: { level: "snapshot" },
      writeConcern: { w: "majority" },
      readPreference: "primary"
    });

    return bookingResult;
  } catch (error) {
    console.error("Booking transaction aborted:", error.message);
    throw error;
  } finally {
    await session.endSession();
  }
}

async function main() {
  try {
    await client.connect();

    const result = await bookSeat(1, "12A", 101, 4500);
    console.log(result);
  } catch (error) {
    console.error(error.message);
  } finally {
    await client.close();
  }
}

main();

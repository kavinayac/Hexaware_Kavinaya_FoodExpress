db = db.getSiblingDB("airline");
db.seats.drop();
db.bookings.drop();
db.seats.insertOne({ _id: "AI101-2A", flight_no: "AI101", seat_no: "2A", status: "Available" });
db.createCollection("bookings");
db.bookings.createIndex({ seat_id: 1 }, { unique: true });

function start(passenger) {
  const session = db.getMongo().startSession();
  session.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } });
  return { passenger, session, d: session.getDatabase("airline") };
}

function book(t) {
  try {
    const r = t.d.seats.updateOne({ _id: "AI101-2A", status: "Available" },
                                  { $set: { status: "Booked" } });
    if (r.modifiedCount !== 1) throw new Error("Seat is already booked");
    t.d.bookings.insertOne({ seat_id: "AI101-2A", passenger: t.passenger, fare: 4500 });
    return true;
  } catch (e) {
    t.session.abortTransaction();
    t.session.endSession();
    print(t.passenger + " aborted: " + (e.codeName || e.message));
    return false;
  }
}

function commit(t) {
  t.session.commitTransaction();
  t.session.endSession();
  print(t.passenger + " committed");
}

// Two sessions try to book the same seat at the same time
const a = start("Ravi");
const b = start("Priya");
const aOk = book(a);
book(b);                 // conflicts with Ravi's uncommitted update
if (aOk) commit(a);

// Priya retries after Ravi has committed
const retry = start("Priya");
if (book(retry)) commit(retry);

printjson(db.seats.find().toArray());
printjson(db.bookings.find({}, { _id: 0 }).toArray());

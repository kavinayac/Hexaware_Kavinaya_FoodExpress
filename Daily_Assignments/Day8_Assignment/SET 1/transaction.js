// Day 8, Task 5: the same transfer as a MongoDB multi-document transaction
// Needs a replica set.  Run with: mongosh transaction.js
db = db.getSiblingDB("bank_day8");
db.accounts.drop();
db.account_txn.drop();
db.accounts.insertMany([
  { _id: 101, holder: "Anitha",  status: "Active", balance: 50000 },
  { _id: 102, holder: "Bala",    status: "Active", balance: 20000 },
  { _id: 103, holder: "Charles", status: "Frozen", balance: 5000 }
]);
db.createCollection("account_txn");

function transfer(from, to, amount, failAfterDebit) {
  const session = db.getMongo().startSession();
  const s = session.getDatabase("bank_day8");
  try {
    session.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } });

    const debit = s.accounts.updateOne(
      { _id: from, status: "Active", balance: { $gte: amount } },
      { $inc: { balance: -amount } });
    if (debit.modifiedCount !== 1) throw new Error("Source inactive or insufficient balance");

    if (failAfterDebit) throw new Error("Deliberate failure after debit");

    const credit = s.accounts.updateOne({ _id: to, status: "Active" }, { $inc: { balance: amount } });
    if (credit.modifiedCount !== 1) throw new Error("Target account not active");

    s.account_txn.insertMany([
      { account_id: from, amount: -amount, date: new Date() },
      { account_id: to,   amount: amount,  date: new Date() }
    ]);
    session.commitTransaction();
    print("Committed");
  } catch (e) {
    session.abortTransaction();
    print("Aborted: " + e.message);
  } finally {
    session.endSession();
  }
}

function show(label) {
  print(label + " -> " + db.accounts.find().sort({ _id: 1 }).toArray()
        .map(a => a._id + ": " + a.balance).join(", "));
}

show("Start");
transfer(101, 102, 10000);        show("After transfer");
transfer(101, 102, 5000, true);   show("After deliberate failure");
transfer(102, 101, 100000);       show("After insufficient balance");
transfer(101, 103, 500);          show("After frozen target");

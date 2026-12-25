
const bank = db.getSiblingDB("bank_day10");
const stream = bank.fraud_alerts.watch([{ $match: { operationType: "insert" } }]);

print("Watching for fraud alerts...");
while (!stream.isClosed()) {
  const e = stream.tryNext();
  if (e) printjson(e.fullDocument);
}

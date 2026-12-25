
const hospital = db.getSiblingDB("hospital_day10");
const stream = hospital.ward_alerts.watch([
  { $match: { operationType: "insert", "fullDocument.severity": "critical" } }
]);

print("Watching for critical ward alerts...");
while (!stream.isClosed()) {
  const e = stream.tryNext();
  if (!e) continue;
  const a = e.fullDocument;
  print(`CRITICAL: ward ${a.ward} at ${a.created_at.toLocaleString()}`);
}

use("BankBranchDB");

db.activityLogs.drop();

// Capped: fixed size, oldest documents are removed first
db.createCollection("activityLogs", { capped: true, size: 1048576, max: 1000 });
db.activityLogs.createIndex({ customerId: 1, event: 1, at: -1 });

db.activityLogs.insertMany([
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-01T10:00:00Z") },
  { customerId: 2, event: "LOGIN", device: "Web", at: ISODate("2026-12-02T10:00:00Z") },
  { customerId: 1, event: "VIEW_BALANCE", device: "Mobile", at: ISODate("2026-12-03T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Web", at: ISODate("2026-12-04T10:00:00Z") },
  { customerId: 3, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-05T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Web", at: ISODate("2026-12-06T10:00:00Z") },
  { customerId: 2, event: "FUND_TRANSFER", device: "Mobile", at: ISODate("2026-12-07T10:00:00Z") },
  { customerId: 1, event: "LOGOUT", device: "Web", at: ISODate("2026-12-08T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-09T10:00:00Z") },
  { customerId: 4, event: "LOGIN", device: "Web", at: ISODate("2026-12-10T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-11T10:00:00Z") },
  { customerId: 3, event: "BILL_PAYMENT", device: "Web", at: ISODate("2026-12-12T10:00:00Z") },
  { customerId: 1, event: "FUND_TRANSFER", device: "Mobile", at: ISODate("2026-12-13T10:00:00Z") },
  { customerId: 2, event: "LOGIN", device: "Web", at: ISODate("2026-12-14T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-15T10:00:00Z") },
  { customerId: 5, event: "LOGIN", device: "Web", at: ISODate("2026-12-16T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-17T10:00:00Z") },
  { customerId: 4, event: "VIEW_BALANCE", device: "Web", at: ISODate("2026-12-18T10:00:00Z") },
  { customerId: 1, event: "LOGIN", device: "Mobile", at: ISODate("2026-12-19T10:00:00Z") },
  { customerId: 2, event: "LOGOUT", device: "Web", at: ISODate("2026-12-20T10:00:00Z") }
]);

print("Total documents: " + db.activityLogs.countDocuments());

// Last five login events of customer 1
printjson(
  db.activityLogs.find({ customerId: 1, event: "LOGIN" })
    .sort({ at: -1 })
    .limit(5)
    .toArray()
);

printjson(db.activityLogs.isCapped());

use("InsuranceDB");

db.claimNotes.drop();
db.claimNotes.insertMany([
  { claimNo: "CLM-001", policyNumber: "POL-2026-1001", status: "Settled", damageCategory: "Collision", filedOn: ISODate("2026-03-02"), settledOn: ISODate("2026-03-20") },
  { claimNo: "CLM-002", policyNumber: "POL-2026-1004", status: "Settled", damageCategory: "Collision", filedOn: ISODate("2026-04-11"), settledOn: ISODate("2026-05-05") },
  { claimNo: "CLM-003", policyNumber: "POL-2026-1007", status: "Settled", damageCategory: "Collision", filedOn: ISODate("2025-08-09"), settledOn: ISODate("2025-09-02") },
  { claimNo: "CLM-004", policyNumber: "POL-2026-1012", status: "Approved", damageCategory: "Collision", filedOn: ISODate("2026-09-15") },
  { claimNo: "CLM-005", policyNumber: "POL-2026-1002", status: "Settled", damageCategory: "Medical", filedOn: ISODate("2026-06-18"), settledOn: ISODate("2026-07-02") },
  { claimNo: "CLM-006", policyNumber: "POL-2026-1008", status: "Settled", damageCategory: "Medical", filedOn: ISODate("2026-07-21"), settledOn: ISODate("2026-08-20") },
  { claimNo: "CLM-007", policyNumber: "POL-2026-1011", status: "Pending", damageCategory: "Medical", filedOn: ISODate("2026-11-10") },
  { claimNo: "CLM-008", policyNumber: "POL-2026-1005", status: "Settled", damageCategory: "Water", filedOn: ISODate("2026-05-30"), settledOn: ISODate("2026-06-27") },
  { claimNo: "CLM-009", policyNumber: "POL-2026-1009", status: "Rejected", damageCategory: "Water", filedOn: ISODate("2026-10-05") },
  { claimNo: "CLM-010", policyNumber: "POL-2026-1013", status: "Pending", damageCategory: "Fire", filedOn: ISODate("2026-11-28") },
  { claimNo: "CLM-011", policyNumber: "POL-2026-1015", status: "Rejected", damageCategory: "Theft", filedOn: ISODate("2026-12-03") },
  { claimNo: "CLM-012", policyNumber: "POL-2026-1006", status: "Settled", damageCategory: "Critical Illness", filedOn: ISODate("2026-02-14"), settledOn: ISODate("2026-03-18") }
]);

// P1. Claims per status
printjson(db.claimNotes.aggregate([
  { $group: { _id: "$status", claims: { $sum: 1 } } },
  { $sort: { claims: -1, _id: 1 } }
]).toArray());

// P2. Average settlement time
printjson(db.claimNotes.aggregate([
  { $match: { status: "Settled" } },
  { $project: { days: { $dateDiff: { startDate: "$filedOn", endDate: "$settledOn", unit: "day" } } } },
  { $group: { _id: null, settledClaims: { $sum: 1 }, avgDays: { $avg: "$days" } } },
  { $project: { _id: 0, settledClaims: 1, avgSettlementDays: { $round: ["$avgDays", 2] } } }
]).toArray());

// P3. Top three damage categories
printjson(db.claimNotes.aggregate([
  { $group: { _id: "$damageCategory", claims: { $sum: 1 } } },
  { $sort: { claims: -1, _id: 1 } },
  { $limit: 3 }
]).toArray());

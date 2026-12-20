

const dbi = db.getSiblingDB("insurance_reporting");

dbi.claims_notes.drop();
dbi.claims_notes.insertMany([
  { claim_id: "CLM-0001", policy_number: "MOT-2026-000101", status: "SETTLED",
    damage_category: "Collision", claimed_amount: 20000,
    reported_at: ISODate("2026-04-10T00:00:00Z"), settled_at: ISODate("2026-04-25T00:00:00Z"),
    notes: [ { at: ISODate("2026-04-11T09:00:00Z"), by: "surveyor", text: "Front bumper and radiator damaged." },
             { at: ISODate("2026-04-25T12:00:00Z"), by: "adjuster", text: "Approved 18000 after depreciation." } ] },
  { claim_id: "CLM-0002", policy_number: "HLT-2026-000102", status: "SETTLED",
    damage_category: "Hospitalisation", claimed_amount: 25000,
    reported_at: ISODate("2026-06-02T00:00:00Z"), settled_at: ISODate("2026-06-20T00:00:00Z"),
    notes: [ { at: ISODate("2026-06-03T10:00:00Z"), by: "adjuster", text: "Discharge summary received." } ] },
  { claim_id: "CLM-0003", policy_number: "MOT-2026-000103", status: "OPEN",
    damage_category: "Theft", claimed_amount: 15000,
    reported_at: ISODate("2026-07-15T00:00:00Z"), settled_at: null,
    notes: [ { at: ISODate("2026-07-16T08:30:00Z"), by: "adjuster", text: "FIR copy awaited." } ] },
  { claim_id: "CLM-0004", policy_number: "HOM-2025-000104", status: "REJECTED",
    damage_category: "Fire", claimed_amount: 12000,
    reported_at: ISODate("2026-03-01T00:00:00Z"), settled_at: null,
    notes: [ { at: ISODate("2026-03-10T14:00:00Z"), by: "investigator", text: "Cause excluded under policy terms." } ] },
  { claim_id: "CLM-0005", policy_number: "MOT-2025-000107", status: "SETTLED",
    damage_category: "Theft", claimed_amount: 25000,
    reported_at: ISODate("2026-01-12T00:00:00Z"), settled_at: ISODate("2026-02-11T00:00:00Z"),
    notes: [ { at: ISODate("2026-02-11T11:00:00Z"), by: "adjuster", text: "Non-traceable report accepted." } ] },
  { claim_id: "CLM-0006", policy_number: "HLT-2025-000111", status: "SETTLED",
    damage_category: "Hospitalisation", claimed_amount: 14000,
    reported_at: ISODate("2026-02-20T00:00:00Z"), settled_at: ISODate("2026-03-10T00:00:00Z"),
    notes: [] },
  { claim_id: "CLM-0007", policy_number: "MOT-2026-000101", status: "SETTLED",
    damage_category: "Collision", claimed_amount: 9000,
    reported_at: ISODate("2026-09-05T00:00:00Z"), settled_at: ISODate("2026-09-15T00:00:00Z"),
    notes: [ { at: ISODate("2026-09-15T09:30:00Z"), by: "adjuster", text: "Minor dent repair paid in full." } ] },
  { claim_id: "CLM-0008", policy_number: "HLT-2026-000106", status: "OPEN",
    damage_category: "Hospitalisation", claimed_amount: 22000,
    reported_at: ISODate("2026-10-10T00:00:00Z"), settled_at: null,
    notes: [ { at: ISODate("2026-10-12T16:00:00Z"), by: "adjuster", text: "Pre-authorisation under review." } ] }
]);


dbi.claims_notes.createIndex({ status: 1 });
dbi.claims_notes.createIndex({ damage_category: 1 });


print("\n--- M1: claims per status ---");
printjson(
  dbi.claims_notes.aggregate([
    { $group:   { _id: "$status", claims: { $sum: 1 }, totalClaimed: { $sum: "$claimed_amount" } } },
    { $project: { _id: 0, status: "$_id", claims: 1, totalClaimed: 1 } },
    { $sort:    { claims: -1, status: 1 } }
  ]).toArray()
);

print("\n--- M2: average settlement time ---");
printjson(
  dbi.claims_notes.aggregate([
    { $match:   { status: "SETTLED", settled_at: { $ne: null } } },
    { $project: { days: { $dateDiff: { startDate: "$reported_at", endDate: "$settled_at", unit: "day" } } } },
    { $group:   { _id: null,
                  settledClaims:     { $sum: 1 },
                  avgSettlementDays: { $avg: "$days" },
                  fastestDays:       { $min: "$days" },
                  slowestDays:       { $max: "$days" } } },
    { $project: { _id: 0, settledClaims: 1,
                  avgSettlementDays: { $round: ["$avgSettlementDays", 2] },
                  fastestDays: 1, slowestDays: 1 } }
  ]).toArray()
);


print("\n--- M3: top three damage categories ---");
printjson(
  dbi.claims_notes.aggregate([
    { $group:   { _id: "$damage_category", claims: { $sum: 1 }, totalClaimed: { $sum: "$claimed_amount" } } },
    { $sort:    { claims: -1, _id: 1 } },
    { $limit:   3 },
    { $project: { _id: 0, damageCategory: "$_id", claims: 1, totalClaimed: 1 } }
  ]).toArray()
);

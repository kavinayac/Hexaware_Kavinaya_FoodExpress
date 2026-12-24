// Run with: mongosh mongo_view.js
const ins = db.getSiblingDB("insurance_day9");

ins.vw_unresolved_complaints.drop();
ins.communications.drop();

ins.communications.insertMany([
  { customer_id: 1, type: "Complaint", subject: "Premium too high", status: "Open", created_at: new Date("2026-12-01") },
  { customer_id: 2, type: "Complaint", subject: "Claim delay", status: "In Progress", created_at: new Date("2026-12-10") },
  { customer_id: 3, type: "Complaint", subject: "Wrong address", status: "Resolved", created_at: new Date("2026-11-20") },
  { customer_id: 1, type: "Enquiry", subject: "Renewal date", status: "Open", created_at: new Date("2026-12-15") }
]);

ins.createView("vw_unresolved_complaints", "communications", [
  { $match: { type: "Complaint", status: { $ne: "Resolved" } } },
  { $project: { _id: 0, customer_id: 1, subject: 1, status: 1, created_at: 1 } }
]);

// Expect customers 1 and 2, oldest first
printjson(ins.vw_unresolved_complaints.find().sort({ created_at: 1 }).toArray());

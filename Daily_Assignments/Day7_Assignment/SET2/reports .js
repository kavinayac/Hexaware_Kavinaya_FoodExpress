const daysAgo = n => new Date(Date.now() - n * 864e5);

["customers", "loans", "repayments"].forEach(c => db[c].drop());
db.customers.insertMany([
  { _id: 1, full_name: "Arun Kumar", city: "Chennai" },
  { _id: 2, full_name: "Bhavani S", city: "Coimbatore" },
  { _id: 3, full_name: "Chitra R", city: "Salem" },
  { _id: 4, full_name: "Dinesh P", city: "Chennai" },
  { _id: 5, full_name: "Eswari M", city: "Madurai" },
  { _id: 6, full_name: "Farook A", city: "Trichy" }
]);
db.loans.insertMany([
  { _id: 1, customer_id: 1, branch_id: 1, branch_name: "Anna Nagar", principal: 500000, status: "ACTIVE" },
  { _id: 2, customer_id: 1, branch_id: 2, branch_name: "RS Puram",   principal: 200000, status: "ACTIVE" },
  { _id: 3, customer_id: 2, branch_id: 1, branch_name: "Anna Nagar", principal: 300000, status: "ACTIVE" },
  { _id: 4, customer_id: 3, branch_id: 2, branch_name: "RS Puram",   principal: 150000, status: "ACTIVE" },
  { _id: 5, customer_id: 4, branch_id: 3, branch_name: "T Nagar",    principal: 900000, status: "ACTIVE" },
  { _id: 6, customer_id: 5, branch_id: 3, branch_name: "T Nagar",    principal: 100000, status: "CLOSED" },
  { _id: 7, customer_id: 2, branch_id: 3, branch_name: "T Nagar",    principal: 50000,  status: "ACTIVE" }
]);
const rep = (id, loan, due, amt, paid) => ({
  _id: id, loan_id: loan, due_date: daysAgo(due), amount_due: amt,
  paid_date: paid === null ? null : daysAgo(paid), amount_paid: paid === null ? 0 : amt });
db.repayments.insertMany([
  rep(1,1,210,10000,208), rep(2,1,180,10000,null), rep(3,1,150,10000,null), rep(4,1,120,10000,null),
  rep(5,1,90,10000,null), rep(6,1,60,10000,null),  rep(7,1,30,10000,null),
  rep(8,2,30,5000,20),
  rep(9,3,100,8000,95), rep(10,3,75,8000,75),
  rep(11,4,40,4000,38), rep(12,4,10,4000,null),
  rep(13,5,200,20000,199), rep(14,5,170,20000,null), rep(15,5,140,20000,null),
  rep(16,5,110,20000,null), rep(17,5,80,20000,null),
  rep(18,6,300,5000,299)
]);
db.repayments.createIndex({ loan_id: 1, paid_date: -1 });
db.loans.createIndex({ customer_id: 1 });

print("\n== P1: active loans with customer details ==");
printjson(db.loans.aggregate([
  { $match: { status: "ACTIVE" } },
  { $lookup: { from: "customers", localField: "customer_id", foreignField: "_id", as: "customer" } },
  { $unwind: "$customer" },
  { $project: { _id: 0, loan_id: "$_id", branch_name: 1, principal: 1,
                customer_name: "$customer.full_name", city: "$customer.city" } },
  { $sort: { principal: -1 } }
]).toArray());

print("\n== P2: loans overdue by more than three instalments ==");
printjson(db.loans.aggregate([
  { $lookup: {
      from: "repayments",
      let: { loanId: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loan_id", "$$loanId"] } } },
        { $group: {
            _id: null,
            total_paid: { $sum: "$amount_paid" },
            overdue_count: { $sum: { $cond: [
              { $and: [ { $eq: [{ $ifNull: ["$paid_date", null] }, null] },
                        { $lt: ["$due_date", "$$NOW"] } ] }, 1, 0 ] } },
            overdue_amount: { $sum: { $cond: [
              { $and: [ { $eq: [{ $ifNull: ["$paid_date", null] }, null] },
                        { $lt: ["$due_date", "$$NOW"] } ] }, "$amount_due", 0 ] } }
        } }
      ],
      as: "summary" } },
  { $unwind: { path: "$summary", preserveNullAndEmptyArrays: true } },
  { $match: { "summary.overdue_count": { $gt: 3 } } },
  { $lookup: { from: "customers", localField: "customer_id", foreignField: "_id", as: "customer" } },
  { $unwind: "$customer" },
  { $project: { _id: 0, loan_id: "$_id", customer_name: "$customer.full_name",
                principal: 1, total_paid: "$summary.total_paid",
                overdue_instalments: "$summary.overdue_count",
                overdue_amount: "$summary.overdue_amount" } },
  { $sort: { overdue_instalments: -1 } }
]).toArray());

print("\n== P3: last repayment per loan ==");
printjson(db.loans.aggregate([
  { $lookup: {
      from: "repayments",
      let: { loanId: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loan_id", "$$loanId"] }, paid_date: { $ne: null } } },
        { $sort: { paid_date: -1 } },
        { $limit: 1 },
        { $project: { _id: 0, paid_date: 1, amount_paid: 1 } }
      ],
      as: "last_repayment" } },
  { $unwind: { path: "$last_repayment", preserveNullAndEmptyArrays: true } },
  { $lookup: { from: "customers", localField: "customer_id", foreignField: "_id", as: "customer" } },
  { $unwind: "$customer" },
  { $project: { _id: 0, loan_id: "$_id", customer_name: "$customer.full_name", status: 1,
                last_paid_date: "$last_repayment.paid_date",
                last_amount: "$last_repayment.amount_paid",
                days_since_last_payment: { $cond: [
                  { $ifNull: ["$last_repayment.paid_date", false] },
                  { $dateDiff: { startDate: "$last_repayment.paid_date", endDate: "$$NOW", unit: "day" } },
                  null ] } } },
  { $sort: { loan_id: 1 } }
]).toArray());

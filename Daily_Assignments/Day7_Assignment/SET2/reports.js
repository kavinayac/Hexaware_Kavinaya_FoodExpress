use("LoanDB");

["customers", "loans", "repayments"].forEach(c => db.getCollection(c).drop());

const daysAgo = n => new Date(Date.now() - n * 24 * 60 * 60 * 1000);

db.customers.insertMany([
  { _id: 1, name: "Aarav Sharma" },
  { _id: 2, name: "Diya Patel" },
  { _id: 3, name: "Ishaan Reddy" },
  { _id: 4, name: "Ananya Gupta" },
  { _id: 5, name: "Vivaan Singh" },
  { _id: 6, name: "Saanvi Rao" },
  { _id: 7, name: "Aditya Joshi" },
  { _id: 8, name: "Kavya Pillai" },
  { _id: 9, name: "Rohan Mehta" },
  { _id: 10, name: "Nisha Verma" }
]);

db.loans.insertMany([
  { _id: 1, customerId: 1, branch: "Anna Nagar", principal: 500000 },
  { _id: 2, customerId: 1, branch: "T Nagar", principal: 300000 },
  { _id: 3, customerId: 2, branch: "Anna Nagar", principal: 200000 },
  { _id: 4, customerId: 3, branch: "T Nagar", principal: 800000 },
  { _id: 5, customerId: 3, branch: "Adyar", principal: 150000 },
  { _id: 6, customerId: 4, branch: "Anna Nagar", principal: 900000 },
  { _id: 7, customerId: 5, branch: "Adyar", principal: 400000 },
  { _id: 8, customerId: 6, branch: "Velachery", principal: 1200000 },
  { _id: 9, customerId: 6, branch: "Velachery", principal: 250000 },
  { _id: 10, customerId: 7, branch: "T Nagar", principal: 350000 },
  { _id: 11, customerId: 8, branch: "Adyar", principal: 600000 },
  { _id: 12, customerId: 9, branch: "Velachery", principal: 100000 }
]);

db.repayments.insertMany([
  { loanId: 1, dueDate: daysAgo(170), amount: 10000, paidDate: daysAgo(170) },
  { loanId: 1, dueDate: daysAgo(140), amount: 10000, paidDate: daysAgo(140) },
  { loanId: 1, dueDate: daysAgo(110), amount: 10000, paidDate: daysAgo(110) },
  { loanId: 1, dueDate: daysAgo(80), amount: 10000, paidDate: daysAgo(80) },
  { loanId: 1, dueDate: daysAgo(50), amount: 10000, paidDate: daysAgo(50) },
  { loanId: 1, dueDate: daysAgo(20), amount: 10000, paidDate: daysAgo(20) },
  { loanId: 1, dueDate: daysAgo(-10), amount: 10000, paidDate: null },
  { loanId: 2, dueDate: daysAgo(170), amount: 6000, paidDate: daysAgo(170) },
  { loanId: 2, dueDate: daysAgo(140), amount: 6000, paidDate: daysAgo(140) },
  { loanId: 2, dueDate: daysAgo(110), amount: 6000, paidDate: daysAgo(110) },
  { loanId: 2, dueDate: daysAgo(80), amount: 6000, paidDate: daysAgo(80) },
  { loanId: 2, dueDate: daysAgo(50), amount: 6000, paidDate: daysAgo(50) },
  { loanId: 2, dueDate: daysAgo(20), amount: 6000, paidDate: null },
  { loanId: 2, dueDate: daysAgo(-10), amount: 6000, paidDate: null },
  { loanId: 3, dueDate: daysAgo(170), amount: 4000, paidDate: daysAgo(170) },
  { loanId: 3, dueDate: daysAgo(140), amount: 4000, paidDate: daysAgo(140) },
  { loanId: 3, dueDate: daysAgo(110), amount: 4000, paidDate: null },
  { loanId: 3, dueDate: daysAgo(80), amount: 4000, paidDate: null },
  { loanId: 3, dueDate: daysAgo(50), amount: 4000, paidDate: null },
  { loanId: 3, dueDate: daysAgo(20), amount: 4000, paidDate: null },
  { loanId: 3, dueDate: daysAgo(-10), amount: 4000, paidDate: null },
  { loanId: 4, dueDate: daysAgo(170), amount: 16000, paidDate: daysAgo(170) },
  { loanId: 4, dueDate: daysAgo(140), amount: 16000, paidDate: daysAgo(140) },
  { loanId: 4, dueDate: daysAgo(110), amount: 16000, paidDate: daysAgo(110) },
  { loanId: 4, dueDate: daysAgo(80), amount: 16000, paidDate: daysAgo(80) },
  { loanId: 4, dueDate: daysAgo(50), amount: 16000, paidDate: daysAgo(50) },
  { loanId: 4, dueDate: daysAgo(20), amount: 16000, paidDate: daysAgo(20) },
  { loanId: 4, dueDate: daysAgo(-10), amount: 16000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(170), amount: 3000, paidDate: daysAgo(170) },
  { loanId: 5, dueDate: daysAgo(140), amount: 3000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(110), amount: 3000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(80), amount: 3000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(50), amount: 3000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(20), amount: 3000, paidDate: null },
  { loanId: 5, dueDate: daysAgo(-10), amount: 3000, paidDate: null },
  { loanId: 6, dueDate: daysAgo(170), amount: 18000, paidDate: daysAgo(170) },
  { loanId: 6, dueDate: daysAgo(140), amount: 18000, paidDate: daysAgo(140) },
  { loanId: 6, dueDate: daysAgo(110), amount: 18000, paidDate: daysAgo(110) },
  { loanId: 6, dueDate: daysAgo(80), amount: 18000, paidDate: daysAgo(80) },
  { loanId: 6, dueDate: daysAgo(50), amount: 18000, paidDate: null },
  { loanId: 6, dueDate: daysAgo(20), amount: 18000, paidDate: null },
  { loanId: 6, dueDate: daysAgo(-10), amount: 18000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(170), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(140), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(110), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(80), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(50), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(20), amount: 8000, paidDate: null },
  { loanId: 7, dueDate: daysAgo(-10), amount: 8000, paidDate: null },
  { loanId: 8, dueDate: daysAgo(170), amount: 24000, paidDate: daysAgo(170) },
  { loanId: 8, dueDate: daysAgo(140), amount: 24000, paidDate: daysAgo(140) },
  { loanId: 8, dueDate: daysAgo(110), amount: 24000, paidDate: daysAgo(110) },
  { loanId: 8, dueDate: daysAgo(80), amount: 24000, paidDate: daysAgo(80) },
  { loanId: 8, dueDate: daysAgo(50), amount: 24000, paidDate: daysAgo(50) },
  { loanId: 8, dueDate: daysAgo(20), amount: 24000, paidDate: daysAgo(20) },
  { loanId: 8, dueDate: daysAgo(-10), amount: 24000, paidDate: null },
  { loanId: 9, dueDate: daysAgo(170), amount: 5000, paidDate: daysAgo(170) },
  { loanId: 9, dueDate: daysAgo(140), amount: 5000, paidDate: daysAgo(140) },
  { loanId: 9, dueDate: daysAgo(110), amount: 5000, paidDate: daysAgo(110) },
  { loanId: 9, dueDate: daysAgo(80), amount: 5000, paidDate: null },
  { loanId: 9, dueDate: daysAgo(50), amount: 5000, paidDate: null },
  { loanId: 9, dueDate: daysAgo(20), amount: 5000, paidDate: null },
  { loanId: 9, dueDate: daysAgo(-10), amount: 5000, paidDate: null },
  { loanId: 10, dueDate: daysAgo(170), amount: 7000, paidDate: daysAgo(170) },
  { loanId: 10, dueDate: daysAgo(140), amount: 7000, paidDate: daysAgo(140) },
  { loanId: 10, dueDate: daysAgo(110), amount: 7000, paidDate: null },
  { loanId: 10, dueDate: daysAgo(80), amount: 7000, paidDate: null },
  { loanId: 10, dueDate: daysAgo(50), amount: 7000, paidDate: null },
  { loanId: 10, dueDate: daysAgo(20), amount: 7000, paidDate: null },
  { loanId: 10, dueDate: daysAgo(-10), amount: 7000, paidDate: null },
  { loanId: 11, dueDate: daysAgo(170), amount: 12000, paidDate: daysAgo(170) },
  { loanId: 11, dueDate: daysAgo(140), amount: 12000, paidDate: daysAgo(140) },
  { loanId: 11, dueDate: daysAgo(110), amount: 12000, paidDate: daysAgo(110) },
  { loanId: 11, dueDate: daysAgo(80), amount: 12000, paidDate: daysAgo(80) },
  { loanId: 11, dueDate: daysAgo(50), amount: 12000, paidDate: daysAgo(50) },
  { loanId: 11, dueDate: daysAgo(20), amount: 12000, paidDate: daysAgo(20) },
  { loanId: 11, dueDate: daysAgo(-10), amount: 12000, paidDate: null },
  { loanId: 12, dueDate: daysAgo(170), amount: 2000, paidDate: daysAgo(170) },
  { loanId: 12, dueDate: daysAgo(140), amount: 2000, paidDate: daysAgo(140) },
  { loanId: 12, dueDate: daysAgo(110), amount: 2000, paidDate: daysAgo(110) },
  { loanId: 12, dueDate: daysAgo(80), amount: 2000, paidDate: daysAgo(80) },
  { loanId: 12, dueDate: daysAgo(50), amount: 2000, paidDate: null },
  { loanId: 12, dueDate: daysAgo(20), amount: 2000, paidDate: null },
  { loanId: 12, dueDate: daysAgo(-10), amount: 2000, paidDate: null }
]);

db.repayments.createIndex({ loanId: 1, paidDate: -1 });

// P1. Loans with customer details
printjson(db.loans.aggregate([
  { $lookup: { from: "customers", localField: "customerId", foreignField: "_id", as: "customer" } },
  { $unwind: "$customer" },
  { $project: { customerName: "$customer.name", branch: 1, principal: 1 } },
  { $sort: { _id: 1 } }
]).toArray());

// P2. Loans with repayment totals
printjson(db.loans.aggregate([
  { $lookup: { from: "repayments", localField: "_id", foreignField: "loanId", as: "r" } },
  { $project: { principal: 1, totalRepaid: { $sum: { $map: {
      input: { $filter: { input: "$r", cond: { $ne: ["$$this.paidDate", null] } } },
      in: "$$this.amount" } } } } },
  { $sort: { _id: 1 } }
]).toArray());

// P3. Last repayment for each loan
printjson(db.loans.aggregate([
  { $lookup: { from: "repayments", localField: "_id", foreignField: "loanId",
      pipeline: [
        { $match: { paidDate: { $ne: null } } },
        { $sort: { paidDate: -1 } },
        { $limit: 1 },
        { $project: { _id: 0, amount: 1, paidDate: 1 } }
      ],
      as: "lastRepayment" } },
  { $unwind: { path: "$lastRepayment", preserveNullAndEmptyArrays: true } },
  { $project: { customerId: 1, lastRepayment: 1 } },
  { $sort: { _id: 1 } }
]).toArray());

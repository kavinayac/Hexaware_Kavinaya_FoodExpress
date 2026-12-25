
db = db.getSiblingDB('retail_returns');

db.stores.drop();
db.stores.insertMany([
  {"_id": 1, "store_name": "Madurai Central", "city": "Madurai", "region": "South"},
  {"_id": 2, "store_name": "Chennai Mall", "city": "Chennai", "region": "South"},
  {"_id": 3, "store_name": "Coimbatore Hub", "city": "Coimbatore", "region": "South"},
  {"_id": 4, "store_name": "Delhi Square", "city": "Delhi", "region": "North"},
  {"_id": 5, "store_name": "Jaipur Plaza", "city": "Jaipur", "region": "North"},
  {"_id": 6, "store_name": "Lucknow Point", "city": "Lucknow", "region": "North"}
]);

db.products.drop();
db.products.insertMany([
  {"_id": 1, "product_name": "Bluetooth Speaker", "category": "Electronics", "price": 2000},
  {"_id": 2, "product_name": "Running Shoes", "category": "Footwear", "price": 2500},
  {"_id": 3, "product_name": "Cotton Shirt", "category": "Apparel", "price": 800},
  {"_id": 4, "product_name": "Mixer Grinder", "category": "Appliances", "price": 3500},
  {"_id": 5, "product_name": "Backpack", "category": "Accessories", "price": 1200},
  {"_id": 6, "product_name": "Water Bottle", "category": "Accessories", "price": 300}
]);

db.sales.drop();
db.sales.insertMany([
  {"_id": 101, "customer_id": 1, "store_id": 1, "product_id": 1, "quantity": 5, "sale_date": "2026-09-02"},
  {"_id": 102, "customer_id": 2, "store_id": 1, "product_id": 2, "quantity": 4, "sale_date": "2026-09-05"},
  {"_id": 103, "customer_id": 3, "store_id": 2, "product_id": 3, "quantity": 20, "sale_date": "2026-09-08"},
  {"_id": 104, "customer_id": 4, "store_id": 2, "product_id": 4, "quantity": 6, "sale_date": "2026-09-12"},
  {"_id": 105, "customer_id": 5, "store_id": 3, "product_id": 5, "quantity": 10, "sale_date": "2026-09-15"},
  {"_id": 106, "customer_id": 6, "store_id": 3, "product_id": 1, "quantity": 8, "sale_date": "2026-09-20"},
  {"_id": 107, "customer_id": 7, "store_id": 4, "product_id": 2, "quantity": 9, "sale_date": "2026-10-01"},
  {"_id": 108, "customer_id": 8, "store_id": 4, "product_id": 4, "quantity": 5, "sale_date": "2026-10-04"},
  {"_id": 109, "customer_id": 1, "store_id": 5, "product_id": 3, "quantity": 15, "sale_date": "2026-10-09"},
  {"_id": 110, "customer_id": 2, "store_id": 5, "product_id": 6, "quantity": 30, "sale_date": "2026-10-15"},
  {"_id": 111, "customer_id": 3, "store_id": 6, "product_id": 5, "quantity": 12, "sale_date": "2026-10-21"},
  {"_id": 112, "customer_id": 4, "store_id": 6, "product_id": 1, "quantity": 7, "sale_date": "2026-11-02"},
  {"_id": 113, "customer_id": 5, "store_id": 1, "product_id": 3, "quantity": 10, "sale_date": "2026-11-06"},
  {"_id": 114, "customer_id": 6, "store_id": 2, "product_id": 6, "quantity": 25, "sale_date": "2026-11-10"},
  {"_id": 115, "customer_id": 7, "store_id": 3, "product_id": 4, "quantity": 9, "sale_date": "2026-11-18"}
]);

db.returns.drop();
db.returns.insertMany([
  {"_id": 201, "sale_id": 101, "return_qty": 1, "reason": "Defective", "return_date": "2026-09-10", "processed_by": 2},
  {"_id": 202, "sale_id": 102, "return_qty": 1, "reason": "Wrong size", "return_date": "2026-09-14", "processed_by": 2},
  {"_id": 203, "sale_id": 103, "return_qty": 1, "reason": "Wrong size", "return_date": "2026-09-20", "processed_by": 3},
  {"_id": 204, "sale_id": 104, "return_qty": 2, "reason": "Damaged", "return_date": "2026-09-22", "processed_by": 8},
  {"_id": 205, "sale_id": 106, "return_qty": 1, "reason": "Defective", "return_date": "2026-10-02", "processed_by": 4},
  {"_id": 206, "sale_id": 107, "return_qty": 2, "reason": "Wrong size", "return_date": "2026-10-11", "processed_by": 5},
  {"_id": 207, "sale_id": 108, "return_qty": 1, "reason": "Damaged", "return_date": "2026-10-16", "processed_by": null},
  {"_id": 208, "sale_id": 109, "return_qty": 2, "reason": "Not as described", "return_date": "2026-10-19", "processed_by": 6},
  {"_id": 209, "sale_id": 111, "return_qty": 1, "reason": "Damaged", "return_date": "2026-11-01", "processed_by": 7},
  {"_id": 210, "sale_id": 112, "return_qty": 1, "reason": "Defective", "return_date": "2026-11-12", "processed_by": 7},
  {"_id": 211, "sale_id": 113, "return_qty": 1, "reason": "Wrong size", "return_date": "2026-11-15", "processed_by": null},
  {"_id": 212, "sale_id": 115, "return_qty": 1, "reason": "Defective", "return_date": "2026-11-28", "processed_by": 4}
]);

db.refunds.drop();
db.refunds.insertMany([
  {"_id": 301, "return_id": 201, "amount": 2000, "refund_date": "2026-09-13"},
  {"_id": 302, "return_id": 202, "amount": 2500, "refund_date": "2026-09-18"},
  {"_id": 303, "return_id": 203, "amount": 800, "refund_date": "2026-09-25"},
  {"_id": 304, "return_id": 204, "amount": 7000, "refund_date": "2026-09-27"},
  {"_id": 305, "return_id": 205, "amount": 2000, "refund_date": "2026-10-06"},
  {"_id": 306, "return_id": 206, "amount": 5000, "refund_date": "2026-10-15"},
  {"_id": 307, "return_id": 208, "amount": 1600, "refund_date": "2026-10-24"},
  {"_id": 308, "return_id": 210, "amount": 2000, "refund_date": "2026-11-18"},
  {"_id": 309, "return_id": 212, "amount": 3500, "refund_date": "2026-12-02"}
]);

db.return_feedback.drop();
db.return_feedback.insertMany([
  {"_id": 1, "return_id": 201, "rating": 2, "comments": "Speaker stopped charging"},
  {"_id": 2, "return_id": 202, "rating": 4, "comments": "Quick exchange desk"},
  {"_id": 3, "return_id": 204, "rating": 1, "comments": "Jar arrived cracked"},
  {"_id": 4, "return_id": 205, "rating": 3, "comments": "Sound was distorted"},
  {"_id": 5, "return_id": 206, "rating": 4, "comments": "Size chart was wrong"},
  {"_id": 6, "return_id": 207, "rating": 1, "comments": "Still waiting for refund"},
  {"_id": 7, "return_id": 208, "rating": 3, "comments": "Colour differed"},
  {"_id": 8, "return_id": 210, "rating": 5, "comments": "Refund was smooth"},
  {"_id": 9, "return_id": 212, "rating": 2, "comments": "Motor made noise"}
]);

// Pipeline 1: Average feedback rating per product
print("\nPipeline 1: Average feedback rating per product");
printjson(db.return_feedback.aggregate([
  { $lookup: { from: "returns", localField: "return_id", foreignField: "_id", as: "ret" } },
  { $unwind: "$ret" },
  { $lookup: { from: "sales", localField: "ret.sale_id", foreignField: "_id", as: "sale" } },
  { $unwind: "$sale" },
  { $lookup: { from: "products", localField: "sale.product_id", foreignField: "_id", as: "prod" } },
  { $unwind: "$prod" },
  { $group: { _id: "$prod.product_name", feedback_count: { $sum: 1 }, avg_rating: { $avg: "$rating" } } },
  { $project: { _id: 0, product_name: "$_id", feedback_count: 1, avg_rating: { $round: ["$avg_rating", 2] } } },
  { $sort: { avg_rating: 1, product_name: 1 } }
]).toArray());

// Pipeline 2: Returns with no feedback
print("\nPipeline 2: Returns with no feedback");
printjson(db.returns.aggregate([
  { $lookup: { from: "return_feedback", localField: "_id", foreignField: "return_id", as: "feedback" } },
  { $match: { feedback: { $size: 0 } } },
  { $project: { _id: 0, return_id: "$_id", reason: 1 } },
  { $sort: { return_id: 1 } }
]).toArray());

// Pipeline 3: Store-wise low ratings (3 or less) and refund value
print("\nPipeline 3: Store-wise low ratings (3 or less) and refund value");
printjson(db.return_feedback.aggregate([
  { $match: { rating: { $lte: 3 } } },
  { $lookup: { from: "returns", localField: "return_id", foreignField: "_id", as: "ret" } },
  { $unwind: "$ret" },
  { $lookup: { from: "sales", localField: "ret.sale_id", foreignField: "_id", as: "sale" } },
  { $unwind: "$sale" },
  { $lookup: { from: "stores", localField: "sale.store_id", foreignField: "_id", as: "store" } },
  { $unwind: "$store" },
  { $lookup: { from: "refunds", localField: "return_id", foreignField: "return_id", as: "refund" } },
  { $group: { _id: "$store.store_name", low_ratings: { $sum: 1 }, refund_value: { $sum: { $sum: "$refund.amount" } } } },
  { $project: { _id: 0, store_name: "$_id", low_ratings: 1, refund_value: 1 } },
  { $sort: { low_ratings: -1, store_name: 1 } }
]).toArray());

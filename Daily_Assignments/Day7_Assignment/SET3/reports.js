
const dbr = db.getSiblingDB("RetailReturns");
dbr.returns.drop();
dbr.returnFeedback.drop();


dbr.returns.insertMany([
  { returnId: 1,  productId: 1, product: "Headphones", category: "Electronics", storeId: 1, store: "Downtown", customerId: 1, reason: "Defective",    refundAmount: 100 },
  { returnId: 2,  productId: 3, product: "Jacket",     category: "Apparel",     storeId: 1, store: "Downtown", customerId: 2, reason: "Wrong size",   refundAmount: 80 },
  { returnId: 3,  productId: 4, product: "Sneakers",   category: "Apparel",     storeId: 1, store: "Downtown", customerId: 2, reason: "Changed mind", refundAmount: 60 },
  { returnId: 4,  productId: 1, product: "Headphones", category: "Electronics", storeId: 2, store: "Uptown",   customerId: 3, reason: "Defective",    refundAmount: 100 },
  { returnId: 5,  productId: 4, product: "Sneakers",   category: "Apparel",     storeId: 3, store: "Harbor",   customerId: 4, reason: "Wrong size",   refundAmount: 120 },
  { returnId: 6,  productId: 1, product: "Headphones", category: "Electronics", storeId: 4, store: "Mall",     customerId: 6, reason: "Defective",    refundAmount: 100 },
  { returnId: 7,  productId: 4, product: "Sneakers",   category: "Apparel",     storeId: 4, store: "Mall",     customerId: 6, reason: "Wrong size",   refundAmount: 60 },
  { returnId: 8,  productId: 5, product: "Lamp",       category: "Home",        storeId: 6, store: "Outlet",   customerId: 8, reason: "Changed mind", refundAmount: null },
  { returnId: 9,  productId: 3, product: "Jacket",     category: "Apparel",     storeId: 6, store: "Outlet",   customerId: 8, reason: "Wrong size",   refundAmount: 80 },
  { returnId: 10, productId: 1, product: "Headphones", category: "Electronics", storeId: 2, store: "Uptown",   customerId: 2, reason: "Defective",    refundAmount: 100 },
  { returnId: 11, productId: 3, product: "Jacket",     category: "Apparel",     storeId: 3, store: "Harbor",   customerId: 5, reason: "Wrong size",   refundAmount: null },
  { returnId: 12, productId: 2, product: "Phone Case", category: "Electronics", storeId: 5, store: "Airport",  customerId: 7, reason: "Defective",    refundAmount: 20 }
]);


dbr.returnFeedback.insertMany([
  { feedbackId: 1, returnId: 1,  rating: 2, comment: "Left ear dead on arrival" },
  { feedbackId: 2, returnId: 2,  rating: 4, comment: "Easy exchange" },
  { feedbackId: 3, returnId: 3,  rating: 5, comment: "Quick refund" },
  { feedbackId: 4, returnId: 4,  rating: 1, comment: "Second faulty pair" },
  { feedbackId: 5, returnId: 6,  rating: 2, comment: "Slow process" },
  { feedbackId: 6, returnId: 8,  rating: 1, comment: "Still waiting for refund" },
  { feedbackId: 7, returnId: 9,  rating: 4, comment: "Fine" },
  { feedbackId: 8, returnId: 11, rating: 1, comment: "No refund after two weeks" },
  { feedbackId: 9, returnId: 4,  rating: 2, comment: "Follow-up: replacement also poor" }
]);
dbr.returnFeedback.createIndex({ returnId: 1 });

print("--- Pipeline 1: rating and refund by reason");
printjson(dbr.returns.aggregate([
  { $lookup: { from: "returnFeedback", localField: "returnId", foreignField: "returnId", as: "fb" } },
  { $unwind: { path: "$fb", preserveNullAndEmptyArrays: true } },
  { $group: {
      _id: "$reason",
      returns:    { $addToSet: "$returnId" },
      avgRating:  { $avg: "$fb.rating" },
      feedbackCount: { $sum: { $cond: [{ $ifNull: ["$fb.rating", false] }, 1, 0] } } } },
  { $project: { reason: "$_id", _id: 0, returnCount: { $size: "$returns" },
                feedbackCount: 1, avgRating: { $round: ["$avgRating", 2] } } },
  { $sort: { avgRating: 1 } }
]).toArray());

print("--- Pipeline 2: returns without feedback, per store");
printjson(dbr.returns.aggregate([
  { $lookup: { from: "returnFeedback", localField: "returnId", foreignField: "returnId", as: "fb" } },
  { $match: { fb: { $size: 0 } } },
  { $group: { _id: "$store", returnsWithoutFeedback: { $sum: 1 }, refundValue: { $sum: { $ifNull: ["$refundAmount", 0] } } } },
  { $sort: { returnsWithoutFeedback: -1, _id: 1 } }
]).toArray());

print("--- Pipeline 3: products with low-rated returns");
printjson(dbr.returns.aggregate([
  { $lookup: {
      from: "returnFeedback",
      let: { rid: "$returnId" },
      pipeline: [
        { $match: { $expr: { $and: [ { $eq: ["$returnId", "$$rid"] }, { $lte: ["$rating", 2] } ] } } },
        { $project: { _id: 0, rating: 1 } } ],
      as: "lowFb" } },
  { $match: { "lowFb.0": { $exists: true } } },
  { $group: { _id: "$product",
              lowRatedReturns: { $sum: 1 },
              refundValue: { $sum: { $ifNull: ["$refundAmount", 0] } },
              unrefunded: { $sum: { $cond: [{ $eq: ["$refundAmount", null] }, 1, 0] } } } },
  { $sort: { lowRatedReturns: -1, _id: 1 } }
]).toArray());

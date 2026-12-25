use("RetailInventoryDB");
	
db.reviews.drop();
db.searchActivity.drop();

db.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: [
        "reviewId",
        "sku",
        "customerId",
        "rating",
        "reviewText",
        "createdAt",
        "verifiedPurchase"
      ],
      properties: {
        reviewId: { bsonType: "string" },
sku: { bsonType: "string", pattern: "^SKU-[0-9]{4}$" },
        customerId: { bsonType: "string" },
        rating: {
          bsonType: "int",
          minimum: 1,
          maximum: 5
        },
        reviewText: {
          bsonType: "string",
          minLength: 1
        },
        createdAt: { bsonType: "date" },
        verifiedPurchase: { bsonType: "bool" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.reviews.createIndex(
  { reviewId: 1 },
  { unique: true }
);

db.reviews.insertMany([
  {
    reviewId: "REV001",
    sku: "SKU-1001",
    customerId: "C001",
    rating: NumberInt(5),
    reviewText: "Excellent wireless mouse. Works smoothly.",
    createdAt: ISODate("2026-12-01"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV002",
    sku: "SKU-1002",
    customerId: "C002",
    rating: NumberInt(4),
    reviewText: "Good book for beginners.",
    createdAt: ISODate("2026-12-02"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV003",
    sku: "SKU-1003",
    customerId: "C003",
    rating: NumberInt(5),
    reviewText: "Mixer grinder has good performance.",
    createdAt: ISODate("2026-12-03"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV004",
    sku: "SKU-1004",
    customerId: "C004",
    rating: NumberInt(3),
    reviewText: "Chair is comfortable but delivery was late.",
    createdAt: ISODate("2026-12-04"),
    verifiedPurchase: false
  },
  {
    reviewId: "REV005",
    sku: "SKU-1005",
    customerId: "C005",
    rating: NumberInt(4),
    reviewText: "Good quality football.",
    createdAt: ISODate("2026-12-05"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV006",
    sku: "SKU-1006",
    customerId: "C006",
    rating: NumberInt(5),
    reviewText: "Very refreshing face wash.",
    createdAt: ISODate("2026-12-06"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV007",
    sku: "SKU-1007",
    customerId: "C007",
    rating: NumberInt(4),
    reviewText: "Good quality organic rice.",
    createdAt: ISODate("2026-12-07"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV008",
    sku: "SKU-1008",
    customerId: "C008",
    rating: NumberInt(5),
    reviewText: "Kids enjoyed these building blocks.",
    createdAt: ISODate("2026-12-08"),
    verifiedPurchase: true
  },
  {
    reviewId: "REV009",
    sku: "SKU-1009",
    customerId: "C009",
    rating: NumberInt(2),
    reviewText: "T-shirt material is not satisfactory.",
    createdAt: ISODate("2026-12-09"),
    verifiedPurchase: false
  },
  {
    reviewId: "REV010",
    sku: "SKU-1001",
    customerId: "C010",
    rating: NumberInt(4),
    reviewText: "Good value for money.",
    createdAt: ISODate("2026-12-10"),
    verifiedPurchase: true
  }
]);
	
db.reviews.find();

db.reviews.find({
  sku: "SKU-1001",
  rating: { $gte: 4 }
});

db.reviews.updateOne(
  { reviewId: "REV004" },
  {
    $set: {
      rating: NumberInt(4),
      reviewText: "Comfortable chair with good quality."
    }
  }
);

db.reviews.find({ reviewId: "REV004" });

db.reviews.deleteOne({ reviewId: "REV009" });

db.reviews.find();

db.reviews.countDocuments();

// Invalid insert: rating 9 breaks the validator
try {
  db.reviews.insertOne({
    reviewId: "REV011", sku: "SKU-1001", customerId: "C011",
    rating: NumberInt(9), reviewText: "Invalid rating",
    createdAt: new Date(), verifiedPurchase: true
  });
} catch (e) {
  print("Rejected: " + e.message);
}

db.createCollection("searchActivity");

db.searchActivity.insertMany([
  {
    customerId: "C001",
    searchTerm: "wireless mouse",
    filters: {
      category: "Electronics",
      minPrice: 100
    },
    device: "Mobile",
    searchedAt: new Date()
  },
  {
    customerId: "C002",
    searchTerm: "python books",
    filters: {
      category: "Books",
      minPrice: 200
    },
    device: "Desktop",
    searchedAt: new Date()
  }
]);

db.searchActivity.find();

db.getCollectionNames();

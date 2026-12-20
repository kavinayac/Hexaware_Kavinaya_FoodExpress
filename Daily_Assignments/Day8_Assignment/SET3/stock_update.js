const { MongoClient } = require("mongodb");

const uri = "mongodb://127.0.0.1:27017";
const client = new MongoClient(uri);

async function reserveStock(productId, quantity) {
  if (!Number.isInteger(quantity) || quantity <= 0) {
    throw new Error("Quantity must be a positive integer");
  }

  try {
    await client.connect();

    const products = client.db("RetailInventoryDB").collection("products");

    const result = await products.updateOne(
      {
        _id: productId,
        stock_quantity: { $gte: quantity }
      },
      {
        $inc: { stock_quantity: -quantity }
      }
    );

    if (result.modifiedCount !== 1) {
      throw new Error("Product not found or insufficient stock");
    }

    return {
      status: "STOCK_RESERVED",
      productId,
      quantity
    };
  } finally {
    await client.close();
  }
}

reserveStock(1001, 2)
  .then(result => console.log(result))
  .catch(error => console.error(error.message));

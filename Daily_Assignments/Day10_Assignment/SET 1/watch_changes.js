// Change streams need a replica set. A single node is enough:
//   mongod --replSet rs0 --dbpath <folder>
//   mongosh --eval "rs.initiate()"      (once)
//
// Terminal 1:  mongosh watch_changes.js      (stop with Ctrl+C)
// Terminal 2:  mongosh
//              use retail_day10
//              db.products.updateOne({ _id: 1 }, { $set: { price: 400 } })
//              db.products.updateMany({}, { $mul: { price: 1.1 } })
const retail = db.getSiblingDB("retail_day10");

retail.products.drop();
// Pre-images let the stream report the old price
retail.createCollection("products", { changeStreamPreAndPostImages: { enabled: true } });
retail.products.insertMany([
  { _id: 1, name: "Rice 5 kg", price: 380 },
  { _id: 2, name: "Sunflower Oil 1 L", price: 140 }
]);

const stream = retail.products.watch(
  [{ $match: { $or: [
      { operationType: "update", "updateDescription.updatedFields.price": { $exists: true } },
      { operationType: "replace" }
  ] } }],
  { fullDocument: "updateLookup", fullDocumentBeforeChange: "whenAvailable" }
);

print("Watching for price changes...");
while (!stream.isClosed()) {
  const e = stream.tryNext();
  if (!e) continue;
  const oldPrice = e.fullDocumentBeforeChange?.price;
  const newPrice = e.updateDescription?.updatedFields?.price ?? e.fullDocument?.price;
  if (oldPrice === newPrice) continue;
  print(`Product ${e.documentKey._id}: ${oldPrice} -> ${newPrice}`);
}

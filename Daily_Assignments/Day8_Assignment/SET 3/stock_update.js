db = db.getSiblingDB("retail_stock");
db.products.drop();
db.products.insertOne({ _id: 1, name: "Laptop", stock: 10, reserved: 0 });

function reserve(qty) {
  const r = db.products.updateOne(
    { _id: 1, stock: { $gte: qty } },
    { $inc: { stock: -qty, reserved: qty } });
  print("Reserve " + qty + ": " + (r.modifiedCount === 1 ? "success" : "insufficient stock"));
}

function release(qty) {
  const r = db.products.updateOne(
    { _id: 1, reserved: { $gte: qty } },
    { $inc: { stock: qty, reserved: -qty } });
  print("Release " + qty + ": " + (r.modifiedCount === 1 ? "success" : "nothing to release"));
}

function show() {
  const p = db.products.findOne({ _id: 1 });
  print("   stock = " + p.stock + ", reserved = " + p.reserved);
}

show();
reserve(3);  show();
reserve(20); show();   
release(3);  show();   

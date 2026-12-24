const retail = db.getSiblingDB("retail_day9");

retail.vw_order_status_counts.drop();
retail.orders.drop();

retail.orders.insertMany([
  { order_no: "ORD-901", status: "Pending" },
  { order_no: "ORD-902", status: "Pending" },
  { order_no: "ORD-903", status: "Shipped" },
  { order_no: "ORD-904", status: "Delivered" }
]);

retail.createView("vw_order_status_counts", "orders", [
  { $group: { _id: "$status", order_count: { $sum: 1 } } },
  { $project: { _id: 0, status: "$_id", order_count: 1 } },
  { $sort: { status: 1 } }
]);

printjson(retail.vw_order_status_counts.find().toArray());

retail.orders.insertOne({ order_no: "ORD-905", status: "Pending" });
printjson(retail.vw_order_status_counts.find().toArray());




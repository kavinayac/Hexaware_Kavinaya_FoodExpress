// =====================================================================
// reports.js  -  Retail Sales Reporting, MongoDB aggregation pipelines
// Run with:  mongosh "mongodb://localhost:27017/retail" reports.js
//
// Data model (orders embed their line items, as is idiomatic in MongoDB):
//   customers : { customer_id, first_name, last_name, city }
//   orders    : { order_id, customer_id, order_date, status,
//                 items: [ { product_id, product_name, category,
//                            quantity, unit_price, discount_pct } ] }
// The same sample data as setup.sql is seeded below, so the results match
// the SQL reports exactly.  "Valid order" = status != "Cancelled".
// =====================================================================

// ---------- 0. Seed (drop + reload so the script is re-runnable) ----------
db = db.getSiblingDB("retail");
db.customers.drop();
db.orders.drop();

db.customers.insertMany([
  { customer_id: 1, first_name: "Asha", last_name: "Raman", city: "Coimbatore" },
  { customer_id: 2, first_name: "Bala", last_name: "Kumar", city: "Chennai" },
  { customer_id: 3, first_name: "Chitra", last_name: "Devi", city: "Coimbatore" },
  { customer_id: 4, first_name: "Dinesh", last_name: "Babu", city: "Madurai" },
  { customer_id: 5, first_name: "Esha", last_name: "Iyer", city: "Chennai" },
  { customer_id: 6, first_name: "Farhan", last_name: "Ali", city: "Bengaluru" },
  { customer_id: 7, first_name: "Gita", last_name: "Nair", city: "Coimbatore" },
  { customer_id: 8, first_name: "Hari", last_name: "Prasad", city: "Madurai" }
]);

db.orders.insertMany([
  { order_id: 101, customer_id: 1, order_date: ISODate("2026-10-05T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 1, product_name: "Wireless Mouse", category: "Electronics", quantity: 2, unit_price: 799, discount_pct: null }, { product_id: 6, product_name: "Steel Water Bottle", category: "Home", quantity: 1, unit_price: 499, discount_pct: null }] },
  { order_id: 102, customer_id: 2, order_date: ISODate("2026-10-12T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 2, product_name: "Mechanical Keyboard", category: "Electronics", quantity: 1, unit_price: 3499, discount_pct: 10 }] },
  { order_id: 103, customer_id: 1, order_date: ISODate("2026-10-20T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 5, product_name: "Running Shoes", category: "Apparel", quantity: 1, unit_price: 2999, discount_pct: null }, { product_id: 4, product_name: "Cotton T-Shirt", category: "Apparel", quantity: 2, unit_price: 599, discount_pct: null }] },
  { order_id: 104, customer_id: 3, order_date: ISODate("2026-10-28T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 3, product_name: "USB-C Hub", category: "Electronics", quantity: 1, unit_price: 1999, discount_pct: null }] },
  { order_id: 105, customer_id: 1, order_date: ISODate("2026-11-03T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 2, product_name: "Mechanical Keyboard", category: "Electronics", quantity: 1, unit_price: 3499, discount_pct: null }, { product_id: 1, product_name: "Wireless Mouse", category: "Electronics", quantity: 1, unit_price: 799, discount_pct: 5 }] },
  { order_id: 106, customer_id: 4, order_date: ISODate("2026-11-10T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 7, product_name: "Desk Lamp", category: "Home", quantity: 2, unit_price: 1299, discount_pct: null }] },
  { order_id: 107, customer_id: 2, order_date: ISODate("2026-11-10T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 4, product_name: "Cotton T-Shirt", category: "Apparel", quantity: 3, unit_price: 599, discount_pct: null }] },
  { order_id: 108, customer_id: 5, order_date: ISODate("2026-11-18T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 5, product_name: "Running Shoes", category: "Apparel", quantity: 2, unit_price: 2999, discount_pct: 10 }] },
  { order_id: 109, customer_id: 1, order_date: ISODate("2026-11-25T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 3, product_name: "USB-C Hub", category: "Electronics", quantity: 2, unit_price: 1999, discount_pct: null }, { product_id: 6, product_name: "Steel Water Bottle", category: "Home", quantity: 2, unit_price: 499, discount_pct: null }] },
  { order_id: 110, customer_id: 3, order_date: ISODate("2026-12-01T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 1, product_name: "Wireless Mouse", category: "Electronics", quantity: 3, unit_price: 799, discount_pct: null }] },
  { order_id: 111, customer_id: 2, order_date: ISODate("2026-12-05T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 5, product_name: "Running Shoes", category: "Apparel", quantity: 1, unit_price: 2999, discount_pct: null }, { product_id: 7, product_name: "Desk Lamp", category: "Home", quantity: 1, unit_price: 1299, discount_pct: null }] },
  { order_id: 112, customer_id: 2, order_date: ISODate("2026-12-12T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 2, product_name: "Mechanical Keyboard", category: "Electronics", quantity: 1, unit_price: 3499, discount_pct: null }] },
  { order_id: 113, customer_id: 5, order_date: ISODate("2026-12-12T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 4, product_name: "Cotton T-Shirt", category: "Apparel", quantity: 1, unit_price: 599, discount_pct: null }, { product_id: 6, product_name: "Steel Water Bottle", category: "Home", quantity: 4, unit_price: 499, discount_pct: null }] },
  { order_id: 114, customer_id: 6, order_date: ISODate("2026-12-15T00:00:00Z"), status: "Pending",
    items: [{ product_id: 3, product_name: "USB-C Hub", category: "Electronics", quantity: 1, unit_price: 1999, discount_pct: null }] },
  { order_id: 115, customer_id: 4, order_date: ISODate("2026-12-18T00:00:00Z"), status: "Cancelled",
    items: [{ product_id: 2, product_name: "Mechanical Keyboard", category: "Electronics", quantity: 2, unit_price: 3499, discount_pct: null }] },
  { order_id: 116, customer_id: 3, order_date: ISODate("2026-12-19T00:00:00Z"), status: "Delivered",
    items: [{ product_id: 7, product_name: "Desk Lamp", category: "Home", quantity: 1, unit_price: 1299, discount_pct: null }, { product_id: 4, product_name: "Cotton T-Shirt", category: "Apparel", quantity: 2, unit_price: 599, discount_pct: null }] }
]);

// ---------- Reusable expressions ----------
// revenue of one line item = qty * price * (1 - discount/100); null discount -> 0
const lineTotal = {
  $multiply: [
    "$items.quantity",
    "$items.unit_price",
    { $subtract: [1, { $divide: [{ $ifNull: ["$items.discount_pct", 0] }, 100] }] }
  ]
};
// Stage pair that collapses line items into one row per order (the "basket"):
// needed so that order counts and average basket are per ORDER, not per line.
const perOrderBasket = [
  { $match: { status: { $ne: "Cancelled" } } },
  { $unwind: "$items" },
  { $group: {
      _id:         "$order_id",
      customer_id: { $first: "$customer_id" },
      order_date:  { $first: "$order_date" },
      units:       { $sum: "$items.quantity" },
      basket:      { $sum: lineTotal } } }
];

// ---------- Report 1: month-wise sales  (SQL Q2) ----------
const monthWiseSales = [
  ...perOrderBasket,
  { $group: {
      _id:        { $dateToString: { format: "%Y-%m", date: "$order_date" } },
      orders:     { $sum: 1 },
      units_sold: { $sum: "$units" },
      revenue:    { $sum: "$basket" } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, sales_month: "$_id", orders: 1, units_sold: 1,
                revenue: { $round: ["$revenue", 2] } } }
];

// ---------- Report 2: top-5 products by revenue  (SQL Q1) ----------
const topProducts = [
  { $match: { status: { $ne: "Cancelled" } } },
  { $unwind: "$items" },
  { $group: {
      _id:          "$items.product_id",
      product_name: { $first: "$items.product_name" },
      category:     { $first: "$items.category" },
      units_sold:   { $sum: "$items.quantity" },
      revenue:      { $sum: lineTotal } } },
  { $sort: { revenue: -1 } },
  { $limit: 5 },
  { $project: { _id: 0, product_id: "$_id", product_name: 1, category: 1,
                units_sold: 1, revenue: { $round: ["$revenue", 2] } } }
];

// ---------- Report 3: average basket value per city  (SQL Q4) ----------
const avgBasketPerCity = [
  ...perOrderBasket,
  { $lookup: { from: "customers", localField: "customer_id",
               foreignField: "customer_id", as: "customer" } },
  { $unwind: "$customer" },
  { $group: {
      _id:              "$customer.city",
      orders:           { $sum: 1 },
      avg_basket_value: { $avg: "$basket" } } },
  { $sort: { avg_basket_value: -1 } },
  { $project: { _id: 0, city: "$_id", orders: 1,
                avg_basket_value: { $round: ["$avg_basket_value", 2] } } }
];

// ---------- Run ----------
print("\n== Month-wise sales ==");
db.orders.aggregate(monthWiseSales).forEach(printjson);
print("\n== Top-5 products by revenue ==");
db.orders.aggregate(topProducts).forEach(printjson);
print("\n== Average basket value per city ==");
db.orders.aggregate(avgBasketPerCity).forEach(printjson);

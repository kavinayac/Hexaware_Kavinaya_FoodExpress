use("LogisticsDB");

["customers", "carriers", "shipments", "deliveryEvents"].forEach(c => db.getCollection(c).drop());

db.customers.insertMany([
  { _id: 1, name: "Aarav Traders", city: "Chennai" },
  { _id: 2, name: "Diya Textiles", city: "Coimbatore" },
  { _id: 3, name: "Ishaan Electronics", city: "Bengaluru" },
  { _id: 4, name: "Ananya Foods", city: "Madurai" },
  { _id: 5, name: "Vivaan Motors", city: "Chennai" },
  { _id: 6, name: "Saanvi Pharma", city: "Salem" },
  { _id: 7, name: "Aditya Stores", city: "Bengaluru" }
]);

db.carriers.insertMany([
  { _id: 1, name: "BlueLine Logistics" },
  { _id: 2, name: "SwiftCargo" },
  { _id: 3, name: "GreenRoute" },
  { _id: 4, name: "MetroFreight" },
  { _id: 5, name: "Southern Express" }
]);

db.shipments.insertMany([
  { _id: 101, customerId: 1, carrierId: 1, promisedDate: ISODate("2026-11-04"), deliveredDate: ISODate("2026-11-04"), cost: 1200 },
  { _id: 102, customerId: 1, carrierId: 2, promisedDate: ISODate("2026-11-06"), deliveredDate: ISODate("2026-11-10"), cost: 1500 },
  { _id: 103, customerId: 1, carrierId: 3, promisedDate: ISODate("2026-11-10"), deliveredDate: ISODate("2026-11-10"), cost: 1800 },
  { _id: 104, customerId: 1, carrierId: 1, promisedDate: ISODate("2026-11-12"), deliveredDate: ISODate("2026-11-17"), cost: 2100 },
  { _id: 105, customerId: 1, carrierId: 2, promisedDate: ISODate("2026-11-14"), deliveredDate: ISODate("2026-11-14"), cost: 1700 },
  { _id: 106, customerId: 2, carrierId: 3, promisedDate: ISODate("2026-11-16"), deliveredDate: ISODate("2026-11-15"), cost: 900 },
  { _id: 107, customerId: 2, carrierId: 4, promisedDate: ISODate("2026-11-19"), deliveredDate: ISODate("2026-11-25"), cost: 2500 },
  { _id: 108, customerId: 2, carrierId: 4, promisedDate: ISODate("2026-11-22"), deliveredDate: ISODate("2026-11-23"), cost: 1100 },
  { _id: 109, customerId: 3, carrierId: 1, promisedDate: ISODate("2026-11-24"), deliveredDate: ISODate("2026-11-24"), cost: 1400 },
  { _id: 110, customerId: 3, carrierId: 2, promisedDate: ISODate("2026-11-27"), deliveredDate: ISODate("2026-12-02"), cost: 2300 },
  { _id: 111, customerId: 3, carrierId: 3, promisedDate: ISODate("2026-11-29"), deliveredDate: ISODate("2026-11-30"), cost: 1600 },
  { _id: 112, customerId: 4, carrierId: 4, promisedDate: ISODate("2026-12-02"), deliveredDate: ISODate("2026-12-06"), cost: 1900 },
  { _id: 113, customerId: 4, carrierId: 1, promisedDate: ISODate("2026-12-06"), deliveredDate: ISODate("2026-12-06"), cost: 1300 },
  { _id: 114, customerId: 5, carrierId: 2, promisedDate: ISODate("2026-12-09"), deliveredDate: ISODate("2026-12-12"), cost: 2200 },
  { _id: 115, customerId: 5, carrierId: 4, promisedDate: ISODate("2026-12-14"), deliveredDate: ISODate("2026-12-20"), cost: 2700 },
  { _id: 116, customerId: 2, carrierId: null, promisedDate: ISODate("2026-12-24"), deliveredDate: null, cost: 800 },
  { _id: 117, customerId: 3, carrierId: 1, promisedDate: ISODate("2026-12-26"), deliveredDate: null, cost: 1000 },
  { _id: 118, customerId: 6, carrierId: null, promisedDate: ISODate("2026-12-27"), deliveredDate: null, cost: 950 }
]);

db.deliveryEvents.insertMany([
  { shipmentId: 101, type: "PickedUp", time: ISODate("2026-11-01T09:00:00Z") },
  { shipmentId: 101, type: "InTransit", time: ISODate("2026-11-01T18:00:00Z") },
  { shipmentId: 101, type: "Delivered", time: ISODate("2026-11-04T16:00:00Z") },
  { shipmentId: 102, type: "PickedUp", time: ISODate("2026-11-03T09:00:00Z") },
  { shipmentId: 102, type: "InTransit", time: ISODate("2026-11-03T18:00:00Z") },
  { shipmentId: 102, type: "Delivered", time: ISODate("2026-11-10T16:00:00Z") },
  { shipmentId: 103, type: "PickedUp", time: ISODate("2026-11-06T09:00:00Z") },
  { shipmentId: 103, type: "InTransit", time: ISODate("2026-11-06T18:00:00Z") },
  { shipmentId: 103, type: "Delivered", time: ISODate("2026-11-10T16:00:00Z") },
  { shipmentId: 104, type: "PickedUp", time: ISODate("2026-11-09T09:00:00Z") },
  { shipmentId: 104, type: "InTransit", time: ISODate("2026-11-09T18:00:00Z") },
  { shipmentId: 104, type: "Delivered", time: ISODate("2026-11-17T16:00:00Z") },
  { shipmentId: 105, type: "PickedUp", time: ISODate("2026-11-11T09:00:00Z") },
  { shipmentId: 105, type: "InTransit", time: ISODate("2026-11-11T18:00:00Z") },
  { shipmentId: 105, type: "Delivered", time: ISODate("2026-11-14T16:00:00Z") },
  { shipmentId: 106, type: "PickedUp", time: ISODate("2026-11-13T09:00:00Z") },
  { shipmentId: 106, type: "InTransit", time: ISODate("2026-11-13T18:00:00Z") },
  { shipmentId: 106, type: "Delivered", time: ISODate("2026-11-15T16:00:00Z") },
  { shipmentId: 107, type: "PickedUp", time: ISODate("2026-11-15T09:00:00Z") },
  { shipmentId: 107, type: "InTransit", time: ISODate("2026-11-15T18:00:00Z") },
  { shipmentId: 107, type: "Delivered", time: ISODate("2026-11-25T16:00:00Z") },
  { shipmentId: 108, type: "PickedUp", time: ISODate("2026-11-19T09:00:00Z") },
  { shipmentId: 108, type: "InTransit", time: ISODate("2026-11-19T18:00:00Z") },
  { shipmentId: 108, type: "Delivered", time: ISODate("2026-11-23T16:00:00Z") },
  { shipmentId: 109, type: "PickedUp", time: ISODate("2026-11-21T09:00:00Z") },
  { shipmentId: 109, type: "InTransit", time: ISODate("2026-11-21T18:00:00Z") },
  { shipmentId: 109, type: "Delivered", time: ISODate("2026-11-24T16:00:00Z") },
  { shipmentId: 110, type: "PickedUp", time: ISODate("2026-11-23T09:00:00Z") },
  { shipmentId: 110, type: "InTransit", time: ISODate("2026-11-23T18:00:00Z") },
  { shipmentId: 110, type: "Delivered", time: ISODate("2026-12-02T16:00:00Z") },
  { shipmentId: 111, type: "PickedUp", time: ISODate("2026-11-26T09:00:00Z") },
  { shipmentId: 111, type: "InTransit", time: ISODate("2026-11-26T18:00:00Z") },
  { shipmentId: 111, type: "Delivered", time: ISODate("2026-11-30T16:00:00Z") },
  { shipmentId: 112, type: "PickedUp", time: ISODate("2026-11-29T09:00:00Z") },
  { shipmentId: 112, type: "InTransit", time: ISODate("2026-11-29T18:00:00Z") },
  { shipmentId: 112, type: "Delivered", time: ISODate("2026-12-06T16:00:00Z") },
  { shipmentId: 113, type: "PickedUp", time: ISODate("2026-12-02T09:00:00Z") },
  { shipmentId: 113, type: "InTransit", time: ISODate("2026-12-02T18:00:00Z") },
  { shipmentId: 113, type: "Delivered", time: ISODate("2026-12-06T16:00:00Z") },
  { shipmentId: 114, type: "PickedUp", time: ISODate("2026-12-06T09:00:00Z") },
  { shipmentId: 114, type: "InTransit", time: ISODate("2026-12-06T18:00:00Z") },
  { shipmentId: 114, type: "Delivered", time: ISODate("2026-12-12T16:00:00Z") },
  { shipmentId: 115, type: "PickedUp", time: ISODate("2026-12-11T09:00:00Z") },
  { shipmentId: 115, type: "InTransit", time: ISODate("2026-12-11T18:00:00Z") },
  { shipmentId: 115, type: "Delivered", time: ISODate("2026-12-20T16:00:00Z") },
  { shipmentId: 116, type: "PickedUp", time: ISODate("2026-12-21T09:00:00Z") },
  { shipmentId: 116, type: "InTransit", time: ISODate("2026-12-21T18:00:00Z") },
  { shipmentId: 117, type: "PickedUp", time: ISODate("2026-12-23T09:00:00Z") },
  { shipmentId: 117, type: "InTransit", time: ISODate("2026-12-23T18:00:00Z") },
  { shipmentId: 118, type: "PickedUp", time: ISODate("2026-12-24T09:00:00Z") },
  { shipmentId: 118, type: "InTransit", time: ISODate("2026-12-24T18:00:00Z") }
]);

db.deliveryEvents.createIndex({ shipmentId: 1 });
db.shipments.createIndex({ customerId: 1 });
db.shipments.createIndex({ carrierId: 1 });

// P1. Shipments with delivery events
printjson(db.shipments.aggregate([
  { $lookup: { from: "deliveryEvents", localField: "_id", foreignField: "shipmentId", as: "events" } },
  { $project: { customerId: 1, "events.type": 1, "events.time": 1 } },
  { $sort: { _id: 1 } }
]).toArray());

// P2. Customers with their shipments
printjson(db.customers.aggregate([
  { $lookup: { from: "shipments", localField: "_id", foreignField: "customerId", as: "shipments" } },
  { $project: { name: 1, totalShipments: { $size: "$shipments" },
                "shipments._id": 1, "shipments.cost": 1 } },
  { $sort: { _id: 1 } }
]).toArray());

// P3. Carriers with delay statistics
printjson(db.carriers.aggregate([
  { $lookup: { from: "shipments", localField: "_id", foreignField: "carrierId", as: "s" } },
  { $unwind: { path: "$s", preserveNullAndEmptyArrays: true } },
  { $addFields: { delayDays: { $cond: [
      { $eq: [ { $type: "$s.deliveredDate" }, "date" ] },
      { $max: [ 0, { $dateDiff: { startDate: "$s.promisedDate", endDate: "$s.deliveredDate", unit: "day" } } ] },
      null ] } } },
  { $group: { _id: "$name", delivered: { $sum: { $cond: [ { $ne: ["$delayDays", null] }, 1, 0 ] } },
              avgDelayDays: { $avg: "$delayDays" }, maxDelayDays: { $max: "$delayDays" } } },
  { $sort: { avgDelayDays: -1 } }
]).toArray());

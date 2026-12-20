db.delivery_events.createIndex({ shipment_id: 1, event_time: 1 });
db.shipments.createIndex({ customer_id: 1 });
db.shipments.createIndex({ carrier_id: 1 });

const shipmentsWithEvents = db.shipments.aggregate([
  { $lookup: {
      from: "delivery_events",
      localField: "_id",
      foreignField: "shipment_id",
      pipeline: [
        { $sort: { event_time: 1 } },
        { $project: { _id: 0, event_type: 1, hub_id: 1, event_time: 1 } }
      ],
      as: "events"
  } },
  { $addFields: {
      event_count: { $size: "$events" },
      last_event:  { $last: "$events.event_type" }
  } },
  { $project: { customer_id: 1, carrier_id: 1, promised_date: 1,
                delivered_date: 1, event_count: 1, last_event: 1, events: 1 } }
]).toArray();
printjson(shipmentsWithEvents);

const customersWithShipments = db.customers.aggregate([
  { $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "customer_id",
      pipeline: [
        { $sort: { ship_date: -1 } },
        { $project: { _id: 1, carrier_id: 1, dest_hub_id: 1,
                      ship_date: 1, delivered_date: 1, cost: 1 } }
      ],
      as: "shipments"
  } },
  { $addFields: {
      shipment_count:  { $size: "$shipments" },
      total_cost:      { $sum: "$shipments.cost" },
      distinct_dest_hubs: { $size: { $setUnion: ["$shipments.dest_hub_id", []] } }
  } },
  { $sort: { total_cost: -1 } }
]).toArray();
printjson(customersWithShipments);

const carrierDelayStats = db.carriers.aggregate([
  { $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "carrier_id",
      pipeline: [
        { $match: { delivered_date: { $ne: null } } },
        { $project: {
            delay_days: { $dateDiff: { startDate: "$promised_date",
                                       endDate: "$delivered_date",
                                       unit: "day" } } } },
        { $group: {
            _id: null,
            delivered_shipments: { $sum: 1 },
            avg_delay_days:      { $avg: "$delay_days" },
            max_delay_days:      { $max: "$delay_days" },
            late_over_2_days:    { $sum: { $cond: [{ $gt: ["$delay_days", 2] }, 1, 0] } }
        } }
      ],
      as: "stats"
  } },
  { $unwind: { path: "$stats", preserveNullAndEmptyArrays: true } },
  { $project: {
      _id: 1, carrier_name: 1,
      delivered_shipments: { $ifNull: ["$stats.delivered_shipments", 0] },
      avg_delay_days:      { $round: ["$stats.avg_delay_days", 2] },
      max_delay_days:      "$stats.max_delay_days",
      late_over_2_days:    { $ifNull: ["$stats.late_over_2_days", 0] }
  } },
  { $sort: { avg_delay_days: -1 } }
]).toArray();
printjson(carrierDelayStats);

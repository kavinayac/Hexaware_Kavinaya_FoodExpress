const tel = db.getSiblingDB("telecom_day9");

tel.vw_unread_counts.drop();
tel.notification_log.drop();

tel.notification_log.insertMany([
  { subscriber_id: 1, message: "Low balance", is_read: false },
  { subscriber_id: 1, message: "Plan expiring", is_read: false },
  { subscriber_id: 2, message: "Recharge successful", is_read: true },
  { subscriber_id: 3, message: "Low balance", is_read: false }
]);

tel.createView("vw_unread_counts", "notification_log", [
  { $match: { is_read: false } },
  { $group: { _id: "$subscriber_id", unread_count: { $sum: 1 } } },
  { $project: { _id: 0, subscriber_id: "$_id", unread_count: 1 } }
]);

printjson(tel.vw_unread_counts.find().sort({ subscriber_id: 1 }).toArray());

use("TelecomDB");

db.usageEvents.drop();
db.usageEvents.insertMany([
  { subscriberId: 1, towerId: "T101", startTime: ISODate("2026-12-20T09:00:00Z"), durationSec: 300 },
  { subscriberId: 2, towerId: "T102", startTime: ISODate("2026-12-20T09:03:00Z"), durationSec: 620 },
  { subscriberId: 3, towerId: "T101", startTime: ISODate("2026-12-20T10:06:00Z"), durationSec: 450 },
  { subscriberId: 4, towerId: "T103", startTime: ISODate("2026-12-20T10:09:00Z"), durationSec: 240 },
  { subscriberId: 5, towerId: "T101", startTime: ISODate("2026-12-20T11:12:00Z"), durationSec: 900 },
  { subscriberId: 6, towerId: "T102", startTime: ISODate("2026-12-20T13:15:00Z"), durationSec: 360 },
  { subscriberId: 7, towerId: "T101", startTime: ISODate("2026-12-20T18:18:00Z"), durationSec: 1200 },
  { subscriberId: 8, towerId: "T103", startTime: ISODate("2026-12-20T18:21:00Z"), durationSec: 780 },
  { subscriberId: 9, towerId: "T101", startTime: ISODate("2026-12-20T18:24:00Z"), durationSec: 330 },
  { subscriberId: 10, towerId: "T102", startTime: ISODate("2026-12-20T19:27:00Z"), durationSec: 1500 },
  { subscriberId: 11, towerId: "T101", startTime: ISODate("2026-12-20T19:30:00Z"), durationSec: 660 },
  { subscriberId: 12, towerId: "T104", startTime: ISODate("2026-12-20T21:33:00Z"), durationSec: 540 },
  { subscriberId: 1, towerId: "T101", startTime: ISODate("2026-12-20T21:36:00Z"), durationSec: 840 },
  { subscriberId: 2, towerId: "T102", startTime: ISODate("2026-12-20T21:39:00Z"), durationSec: 420 },
  { subscriberId: 3, towerId: "T103", startTime: ISODate("2026-12-20T21:42:00Z"), durationSec: 480 },
  { subscriberId: 4, towerId: "T101", startTime: ISODate("2026-12-20T21:45:00Z"), durationSec: 600 }
]);

// P1. Hourly usage: Shows the number of sessions and total minutes for each hour (UTC).
printjson(db.usageEvents.aggregate([
  { $group: { _id: { $hour: "$startTime" }, sessions: { $sum: 1 }, totalSec: { $sum: "$durationSec" } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, hour: "$_id", sessions: 1, totalMinutes: { $round: [ { $divide: ["$totalSec", 60] }, 2 ] } } }
]).toArray());

// P2. Average session length: Measures how long a session lasts on average.
printjson(db.usageEvents.aggregate([
  { $group: { _id: null, sessions: { $sum: 1 }, avgSec: { $avg: "$durationSec" } } },
  { $project: { _id: 0, sessions: 1, avgSessionSec: { $round: ["$avgSec", 2] } } }
]).toArray());

// P3. Busiest cell tower: Finds the tower that handled the most sessions.
printjson(db.usageEvents.aggregate([
  { $group: { _id: "$towerId", sessions: { $sum: 1 } } },
  { $sort: { sessions: -1, _id: 1 } },
  { $limit: 1 }
]).toArray());

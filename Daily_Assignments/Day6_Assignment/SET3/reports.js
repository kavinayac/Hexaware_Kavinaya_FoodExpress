
if (db.usage_events.countDocuments() === 0) {
  let seed = 2026;                                   
  const rnd = () => (seed = (seed * 1664525 + 1013904223) % 4294967296) / 4294967296;
  const pick = a => a[Math.floor(rnd() * a.length)];
  const towers  = [["TWR-CBE-01","Tamil Nadu"],["TWR-CBE-02","Tamil Nadu"],["TWR-CHN-07","Tamil Nadu"],
                   ["TWR-KOC-03","Kerala"],["TWR-BLR-11","Karnataka"],["TWR-DEL-05","Delhi"]];
  const towerWeights = [5, 3, 3, 2, 2, 1];           
  const weighted = () => { let r = rnd() * 16, i = 0; while (r >= towerWeights[i]) { r -= towerWeights[i]; i++; } return towers[i]; };
 
  const hours = [0,1,2,3,4,5,6,7,7,8,8,8,9,9,10,11,12,13,14,15,16,17,18,18,19,19,20,20,20,21,21,22,23];
  const docs = [];
  for (let n = 1; n <= 600; n++) {
    const [tower, circle] = weighted();
    const day = 1 + Math.floor(rnd() * 19);
    const isData = rnd() < 0.7;
    const sid = 1 + Math.floor(rnd() * 18);
    const start = new Date(Date.UTC(2026, 11, day, pick(hours), Math.floor(rnd() * 60), Math.floor(rnd() * 60)) - 330 * 60000); // hour given in IST
    docs.push({
      event_id: n,
      subscriber_id: sid,
      msisdn: "98" + String(40000000 + sid * 137).padStart(8, "0"),
      circle: circle,
      cell_tower_id: tower,
      event_type: isData ? "DATA_SESSION" : "VOICE_CALL",
      start_time: start,
      duration_sec: rnd() < 0.05 ? null : 30 + Math.floor(rnd() * (isData ? 1800 : 900)),   // ~5% missing
      data_mb: isData ? (rnd() < 0.05 ? null : Math.round(rnd() * 900 * 10) / 10) : null
    });
  }
  db.usage_events.insertMany(docs);
  db.usage_events.createIndex({ start_time: 1 });
  db.usage_events.createIndex({ cell_tower_id: 1 });
}

const hourlyUsage = [
  { $match: { start_time: { $gte: ISODate("2026-11-30T18:30:00Z"),   
                            $lt:  ISODate("2026-12-19T18:30:00Z") } } },
  { $group: {
      _id:           { $hour: { date: "$start_time", timezone: "+05:30" } },
      events:        { $sum: 1 },
      data_sessions: { $sum: { $cond: [{ $eq: ["$event_type", "DATA_SESSION"] }, 1, 0] } },
      voice_calls:   { $sum: { $cond: [{ $eq: ["$event_type", "VOICE_CALL"] },  1, 0] } },
      total_data_mb: { $sum: "$data_mb" },
      total_sec:     { $sum: "$duration_sec" } } },
  { $project: { _id: 1, events: 1, data_sessions: 1, voice_calls: 1,
                total_data_mb: { $round: ["$total_data_mb", 1] },
                total_minutes: { $round: [{ $divide: ["$total_sec", 60] }, 1] } } },
  { $sort: { _id: 1 } }
];


const avgSessionLength = [
  { $match: { event_type: "DATA_SESSION", duration_sec: { $ne: null } } },
  { $facet: {
      by_circle: [
        { $group: { _id: "$circle", sessions: { $sum: 1 }, avg_sec: { $avg: "$duration_sec" } } } ],
      overall: [
        { $group: { _id: "ALL CIRCLES", sessions: { $sum: 1 }, avg_sec: { $avg: "$duration_sec" } } } ] } },
  { $project: { rows: { $concatArrays: ["$by_circle", "$overall"] } } },
  { $unwind: "$rows" },
  { $replaceRoot: { newRoot: "$rows" } },
  { $project: { _id: 0, circle: "$_id", sessions: 1,
                avg_session_sec: { $round: ["$avg_sec", 1] },
                avg_session_min: { $round: [{ $divide: ["$avg_sec", 60] }, 2] } } },
  { $sort: { avg_session_sec: -1 } }
];


const busiestTower = [
  { $group: { _id: "$cell_tower_id",
              circle:      { $first: "$circle" },
              events:      { $sum: 1 },
              subs:        { $addToSet: "$subscriber_id" },
              total_data_mb: { $sum: "$data_mb" } } },
  { $project: { _id: 0, tower: "$_id", circle: 1, events: 1,
                unique_subscribers: { $size: "$subs" },
                total_data_mb: { $round: ["$total_data_mb", 1] } } },
  { $sort: { events: -1, total_data_mb: -1 } }
];


print("== Pipeline 1: hourly usage ==");
printjson(db.usage_events.aggregate(hourlyUsage).toArray());
print("== Pipeline 2: average session length ==");
printjson(db.usage_events.aggregate(avgSessionLength).toArray());
print("== Pipeline 3: busiest cell tower (top 1 shown last) ==");
const towerRanking = db.usage_events.aggregate(busiestTower).toArray();
printjson(towerRanking);
print("Busiest tower:", towerRanking[0].tower, "with", towerRanking[0].events, "events");

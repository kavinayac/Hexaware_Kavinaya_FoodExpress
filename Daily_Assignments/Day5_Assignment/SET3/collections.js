use("HospitalDB");

db.clinicalNotes.drop();

db.createCollection("clinicalNotes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["patientId", "visitId", "diagnosis", "doctor", "noteDate"],
      properties: {
        patientId: { bsonType: "int", minimum: 1 },
        visitId:   { bsonType: "int", minimum: 1 },
        diagnosis: { bsonType: "string", minLength: 1 },
        doctor:    { bsonType: "string" },
        noteDate:  { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.clinicalNotes.createIndex({ diagnosis: 1 });

db.clinicalNotes.insertMany([
  // Shape 1: consultation note with vitals
  {
    patientId: NumberInt(1), visitId: NumberInt(1), diagnosis: "Hypertension",
    doctor: "Dr. Anil Kumar", noteDate: ISODate("2026-10-05"),
    vitals: { bp: "150/95", pulse: NumberInt(82) },
    advice: "Reduce salt and walk daily"
  },
  {
    patientId: NumberInt(11), visitId: NumberInt(11), diagnosis: "Hypertension",
    doctor: "Dr. Pooja Iyer", noteDate: ISODate("2026-12-09"),
    vitals: { bp: "145/92", pulse: NumberInt(78) },
    advice: "Review in one month"
  },
  // Shape 2: procedure note with follow-ups
  {
    patientId: NumberInt(3), visitId: NumberInt(3), diagnosis: "Fracture",
    doctor: "Dr. Mohan Das", noteDate: ISODate("2026-11-02"),
    procedure: { name: "Casting", limb: "Left forearm" },
    imaging: ["X-ray front", "X-ray side"],
    followUps: [ { date: ISODate("2026-11-16"), remark: "Healing well" } ]
  }
]);

// Query by diagnosis
printjson(db.clinicalNotes.find({ diagnosis: "Hypertension" }).toArray());
printjson(db.clinicalNotes.find({ diagnosis: "Fracture" }).toArray());

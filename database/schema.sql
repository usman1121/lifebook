PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS outreach_tasks;
DROP TABLE IF EXISTS checkins;
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS recommendations;
DROP TABLE IF EXISTS care_plan_tasks;
DROP TABLE IF EXISTS patient_profiles;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('patient', 'doctor', 'outreach')),
  phone TEXT,
  location_type TEXT CHECK (location_type IN ('urban', 'rural', 'remote')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE doctors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  specialty TEXT NOT NULL,
  languages TEXT NOT NULL,
  experience_years INTEGER NOT NULL,
  response_minutes INTEGER NOT NULL,
  bio TEXT NOT NULL,
  best_for TEXT NOT NULL,
  match_score INTEGER NOT NULL
);

CREATE TABLE patient_profiles (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  age INTEGER NOT NULL,
  main_concern TEXT NOT NULL,
  symptom_duration_days INTEGER NOT NULL,
  temperature_c REAL,
  risk_signs TEXT NOT NULL DEFAULT '[]',
  medical_history TEXT,
  current_medicine TEXT,
  emergency_contact TEXT,
  priority_score INTEGER NOT NULL,
  priority_band TEXT NOT NULL
);

CREATE TABLE recommendations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  doctor_id INTEGER NOT NULL REFERENCES doctors(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  source TEXT NOT NULL,
  saved INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE appointments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  doctor_id INTEGER NOT NULL REFERENCES doctors(id) ON DELETE CASCADE,
  appointment_time TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('not_booked', 'booked', 'escalating', 'completed')),
  notes TEXT
);

CREATE TABLE chat_messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  doctor_id INTEGER NOT NULL REFERENCES doctors(id) ON DELETE CASCADE,
  sender_role TEXT NOT NULL CHECK (sender_role IN ('patient', 'doctor')),
  message TEXT NOT NULL,
  sent_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE checkins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  temperature_c REAL NOT NULL,
  mood TEXT NOT NULL,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE care_plan_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  completed INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE outreach_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  task_type TEXT NOT NULL,
  status TEXT NOT NULL,
  notes TEXT,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (id, full_name, role, phone, location_type) VALUES
  (1, 'Aster Mohammed', 'patient', '+251 911 204 118', 'rural'),
  (2, 'Dr. Hana Bekele', 'doctor', '+251 911 550 100', 'urban'),
  (3, 'Dr. Meron Tesfaye', 'doctor', '+251 911 550 101', 'urban'),
  (4, 'Rural Outreach Team', 'outreach', '+251 911 550 200', 'remote');

INSERT INTO doctors (id, user_id, specialty, languages, experience_years, response_minutes, bio, best_for, match_score) VALUES
  (1, 2, 'General medicine and infectious disease screening', 'Amharic, English', 9, 10, 'General physician focused on fever, infection screening, patient education, and referral decisions.', 'Fever', 94),
  (2, 3, 'Respiratory care and emergency triage', 'Amharic, English', 11, 8, 'Respiratory care doctor focused on breathing difficulty, emergency escalation, and urgent referral coordination.', 'Breathing risk', 97);

INSERT INTO patient_profiles (
  user_id, age, main_concern, symptom_duration_days, temperature_c, risk_signs,
  medical_history, current_medicine, emergency_contact, priority_score, priority_band
) VALUES (
  1, 34, 'Fever or infection symptoms', 3, 38.2, '[]',
  'Penicillin allergy, past malaria treatment',
  'Paracetamol when fever rises',
  'Brother: +251 911 204 118',
  60, 'Priority appointment'
);

INSERT INTO recommendations (patient_id, doctor_id, label, title, body, source, saved) VALUES
  (1, 1, 'Today', 'Track fever every 6 hours', 'Record temperature, drink fluids, and message the doctor if it rises above 39 C.', 'Doctor guidance', 0),
  (1, 1, 'Awareness', 'Watch for dehydration signs', 'Dry mouth, dizziness, or very little urine should be reported in the daily chat.', 'Based on profile', 0),
  (1, 1, 'Follow-up', 'Prepare for today''s call', 'Keep your medicine, temperature notes, and emergency contact nearby.', 'Care plan', 0);

INSERT INTO chat_messages (patient_id, doctor_id, sender_role, message, sent_at) VALUES
  (1, 1, 'doctor', 'I reviewed your profile and symptoms. Please tell me if your fever is higher today.', '2026-06-06 08:10:00'),
  (1, 1, 'patient', 'It is still around 38.2 and I feel tired.', '2026-06-06 08:12:00'),
  (1, 1, 'doctor', 'Drink fluids, avoid taking extra medicine beyond the dose, and keep your phone nearby for today''s appointment.', '2026-06-06 08:15:00');

INSERT INTO checkins (patient_id, temperature_c, mood, note, created_at) VALUES
  (1, 38.2, 'Tired', 'Fever and headache reported to Dr. Hana.', '2026-06-06 08:15:00'),
  (1, 38.6, 'Tired', 'Outreach reminder sent because clinic access is limited.', '2026-06-05 19:40:00');

INSERT INTO care_plan_tasks (patient_id, title, body, completed) VALUES
  (1, 'Complete patient intake', 'Profile, symptoms, medicine, and location are ready for doctor review.', 1),
  (1, 'Book matched doctor', 'Choose the best slot with Dr. Hana Bekele today.', 0),
  (1, 'Send daily check-in', 'Log temperature, mood, and symptoms for the doctor.', 0),
  (1, 'Outreach follow-up', 'Coordinator confirms phone access, route, and transport support.', 0);

INSERT INTO outreach_tasks (patient_id, task_type, status, notes) VALUES
  (1, 'appointment', 'action', 'Call patient, confirm transport, and reschedule with the same doctor.'),
  (1, 'medicine', 'pending', 'Local health worker needs prescription confirmation before delivery.'),
  (1, 'awareness', 'ready', 'Group patients by topic: fever, maternal health, chronic care, and sanitation.');

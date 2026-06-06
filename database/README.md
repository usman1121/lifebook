# CareBridge SQLite Database

This folder contains a local SQLite data model for the no-backend prototype.

- `schema.sql` creates and seeds the database.
- `carebridge.sqlite` is generated from `schema.sql`.

The standalone `index.html` runs in the browser and uses in-page state for the demo. A plain HTML file cannot directly query a local SQLite file without a backend or a WebAssembly SQLite runtime, so this database is included as the project data model and can be used later by a backend, desktop wrapper, or SQLite-in-browser layer.

Regenerate the database:

```bash
sqlite3 database/carebridge.sqlite < database/schema.sql
```

Main tables:

- `users`
- `doctors`
- `patient_profiles`
- `recommendations`
- `appointments`
- `chat_messages`
- `checkins`
- `care_plan_tasks`
- `outreach_tasks`

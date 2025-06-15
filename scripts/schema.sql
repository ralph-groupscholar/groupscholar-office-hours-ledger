CREATE SCHEMA IF NOT EXISTS gs_office_hours;

CREATE TABLE IF NOT EXISTS gs_office_hours.slots (
  id SERIAL PRIMARY KEY,
  slot_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  mentor_name TEXT NOT NULL,
  location TEXT NOT NULL,
  mode TEXT NOT NULL,
  capacity INTEGER NOT NULL CHECK (capacity > 0),
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS gs_office_hours.bookings (
  id SERIAL PRIMARY KEY,
  slot_id INTEGER NOT NULL REFERENCES gs_office_hours.slots(id) ON DELETE CASCADE,
  scholar_name TEXT NOT NULL,
  scholar_email TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'booked',
  attended BOOLEAN,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS slots_date_idx ON gs_office_hours.slots(slot_date);
CREATE INDEX IF NOT EXISTS bookings_slot_idx ON gs_office_hours.bookings(slot_id);

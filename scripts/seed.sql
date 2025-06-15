INSERT INTO gs_office_hours.slots (slot_date, start_time, end_time, mentor_name, location, mode, capacity)
VALUES
  ('2026-02-10', '09:00', '10:00', 'Avery Liu', 'Zoom', 'virtual', 6),
  ('2026-02-11', '14:00', '15:30', 'Jordan Patel', 'Chicago Office', 'in-person', 4),
  ('2026-02-12', '16:00', '17:00', 'Samira Khan', 'Zoom', 'virtual', 5);

INSERT INTO gs_office_hours.bookings (slot_id, scholar_name, scholar_email, status, attended)
VALUES
  (1, 'Marisol Rivera', 'marisol.rivera@example.org', 'booked', NULL),
  (1, 'Kofi Mensah', 'kofi.mensah@example.org', 'booked', NULL),
  (2, 'Priya Desai', 'priya.desai@example.org', 'booked', TRUE);

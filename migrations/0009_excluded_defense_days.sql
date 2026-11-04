-- Keep assignment-specific cancellations when timetable queues are regenerated.
CREATE TABLE excluded_defense_days (
  assignment_id INTEGER NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
  session_date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  PRIMARY KEY (assignment_id, session_date, start_time)
);

-- A booking arriving while the admin form is open must also prevent deletion.
CREATE TRIGGER protect_booked_defense_day_exclusion
BEFORE INSERT ON excluded_defense_days
WHEN EXISTS (
  SELECT 1 FROM defense_sessions ds JOIN queue_entries q ON q.session_id = ds.id
  WHERE ds.assignment_id = NEW.assignment_id
    AND ds.session_date = NEW.session_date AND ds.start_time = NEW.start_time
)
BEGIN
  SELECT RAISE(ABORT, 'Move or remove booked spots before deleting this defense day.');
END;

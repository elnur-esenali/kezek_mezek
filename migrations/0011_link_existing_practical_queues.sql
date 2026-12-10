-- Some live queues were added by hand before the new timetable, so their rule ID is null
-- and is_additional is 1. Convert only exact practical weekday/start matches, keeping IDs and bookings.
UPDATE defense_sessions AS ds SET
  end_time = (SELECT r.end_time FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER)
      AND r.start_time = ds.start_time LIMIT 1),
  room = (SELECT r.room FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER)
      AND r.start_time = ds.start_time LIMIT 1),
  schedule_rule_id = (SELECT r.id FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER)
      AND r.start_time = ds.start_time LIMIT 1),
  is_additional = 0
WHERE ds.session_date >= '2026-12-07' AND ds.is_additional = 1
  AND EXISTS (SELECT 1 FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER)
      AND r.start_time = ds.start_time);

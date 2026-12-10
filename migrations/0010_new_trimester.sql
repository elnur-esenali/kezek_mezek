-- Keep subject IDs (and their assignments) when replacing names used in the old app.
UPDATE subjects SET name = 'WEB Technologies 2 (Back End)'
WHERE name = 'Web Technologies 2' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'WEB Technologies 2 (Back End)' COLLATE NOCASE);
UPDATE subjects SET name = 'Computer Organisation and Architecture'
WHERE name = 'Computer organization and arch' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Organisation and Architecture' COLLATE NOCASE);
UPDATE subjects SET name = 'Computer Organisation and Architecture'
WHERE name = 'Computer organization and architecture' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Organisation and Architecture' COLLATE NOCASE);
UPDATE subjects SET name = 'Computer Organisation and Architecture'
WHERE name = 'Computer organisation and arch' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computer Organisation and Architecture' COLLATE NOCASE);
UPDATE subjects SET name = 'Computational Mathematics'
WHERE name = 'Computational math' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Computational Mathematics' COLLATE NOCASE);
UPDATE subjects SET name = 'Kazakh (Russian) Language 2 (C1)'
WHERE name = 'Kazakh (Russian) Language II' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Kazakh (Russian) Language 2 (C1)' COLLATE NOCASE);
UPDATE subjects SET name = 'Kazakh (Russian) Language 2 (C1)'
WHERE name = 'Kazakh (Russian) Language 2' COLLATE NOCASE
  AND NOT EXISTS (SELECT 1 FROM subjects WHERE name = 'Kazakh (Russian) Language 2 (C1)' COLLATE NOCASE);

INSERT OR IGNORE INTO subjects (name, color) VALUES
  ('WEB Technologies 2 (Back End)', '#A670D7'),
  ('Computer Organisation and Architecture', '#4F82D9'),
  ('Computational Mathematics', '#6867DD'),
  ('Advanced programming 1', '#D29650'),
  ('Kazakh (Russian) Language 2 (C1)', '#D57891'),
  ('Blockchain Technologies 1', '#54A89E');

UPDATE subjects SET archived = 0 WHERE name IN (
  'WEB Technologies 2 (Back End)', 'Computer Organisation and Architecture',
  'Computational Mathematics', 'Advanced programming 1',
  'Kazakh (Russian) Language 2 (C1)', 'Blockchain Technologies 1'
);
UPDATE subjects SET archived = 1 WHERE name IN (
  'Operating Systems', 'Design and Analysis of Algorithms',
  'Web Technologies I (Frontend)', 'Introduction to Finance',
  'Kazakh (Russian) Language I (Advanced)'
);

-- Inactive legacy rules retain their IDs for historical queues. Only photographed practicals become active.
UPDATE schedule_rules SET active = 0;
WITH slots(name, weekday, start_time, end_time, room) AS (VALUES
  ('WEB Technologies 2 (Back End)', 1, '12:00', '13:55', 'C1.1.222'),
  ('Computer Organisation and Architecture', 2, '13:05', '13:55', 'C1.3.327 Computer Service Lab'),
  ('Computational Mathematics', 2, '16:00', '16:50', 'C1.2.249L'),
  ('Advanced programming 1', 3, '11:00', '12:50', 'C1.1.232K'),
  ('Computational Mathematics', 3, '14:00', '15:50', 'C1.1.347P'),
  ('WEB Technologies 2 (Back End)', 4, '12:00', '12:50', 'C1.1.239K (1C)'),
  ('Computer Organisation and Architecture', 4, '14:00', '15:50', 'C1.3.328 lab'),
  ('Kazakh (Russian) Language 2 (C1)', 4, '16:00', '17:50', 'C1.1.256P'),
  ('Advanced programming 1', 5, '12:00', '12:50', 'C1.1.353K'),
  ('Blockchain Technologies 1', 5, '17:00', '17:50', 'C1.1.244K'),
  ('Kazakh (Russian) Language 2 (C1)', 6, '11:00', '13:55', 'Online'),
  ('Blockchain Technologies 1', 6, '18:00', '19:50', 'C1.1.227P')
)
INSERT INTO schedule_rules (subject_id, weekday, start_time, end_time, room, kind, active)
SELECT s.id, slots.weekday, slots.start_time, slots.end_time, slots.room, 'practical', 1
FROM slots JOIN subjects s ON s.name = slots.name COLLATE NOCASE WHERE 1
ON CONFLICT(subject_id, weekday, start_time, kind)
DO UPDATE SET end_time = excluded.end_time, room = excluded.room, active = 1;

-- Align future timetable queues with the new practical, including older queues whose rule ID is null.
-- Updating a queue keeps its ID and every booked place.
UPDATE defense_sessions AS ds SET
  start_time = (SELECT r.start_time FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER) LIMIT 1),
  end_time = (SELECT r.end_time FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER) LIMIT 1),
  room = (SELECT r.room FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER) LIMIT 1),
  schedule_rule_id = (SELECT r.id FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER) LIMIT 1)
WHERE ds.session_date >= '2026-12-07' AND ds.is_additional = 0
  AND EXISTS (SELECT 1 FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = ds.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', ds.session_date) AS INTEGER));

DELETE FROM defense_sessions WHERE session_date >= '2026-12-07'
  AND is_additional = 0
  AND NOT EXISTS (SELECT 1 FROM queue_entries q WHERE q.session_id = defense_sessions.id)
  AND NOT EXISTS (SELECT 1 FROM schedule_rules r JOIN assignments a ON a.subject_id = r.subject_id
    WHERE a.id = defense_sessions.assignment_id AND r.active = 1 AND r.kind = 'practical'
      AND r.weekday = CAST(strftime('%w', defense_sessions.session_date) AS INTEGER)
      AND r.start_time = defense_sessions.start_time);

-- This app now stores only defense weeks and queues.
ALTER TABLE assignments DROP COLUMN submission_due_at;

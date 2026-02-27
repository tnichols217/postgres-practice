alter user postgres with password 'password';

CREATE TABLE NurseNote (
    patient_id INTEGER PRIMARY KEY,
    address TEXT,
    note_text TEXT,
    visit_date DATE
);

INSERT INTO NurseNote VALUES
(101, 'Cleveland, OH', 'child anxious after vaccination', '2025-02-12'),
(102, 'Akron, OH', 'persistent cough no fever', '2025-03-18'),
(103, 'Columbus, OH', 'vaccination follow-up mild fever', '2025-03-20');

CREATE TABLE NurseNoteVec (
    patient_id INTEGER REFERENCES NurseNote(patient_id),
    v1 DOUBLE PRECISION,
    v2 DOUBLE PRECISION,
    v3 DOUBLE PRECISION
);

INSERT INTO NurseNoteVec VALUES
(101, 0.1761, 0.4771, 0.0),
(102, 0.0,    0.0,    0.4771),
(103, 0.1761, 0.0,    0.0);

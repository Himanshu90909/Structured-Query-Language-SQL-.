-- 09 | Match each lab result to an encounter and validate patient/timing consistency.
USE healthcare_reliability;

CREATE OR REPLACE VIEW vw_lab_reconciliation AS
SELECT l.lab_id, l.encounter_id, l.patient_id, l.collected_at,
       e.patient_id AS encounter_patient_id, e.admit_at, e.discharge_at,
       l.analyte, l.result_value, l.unit, l.flag,
       CASE
         WHEN e.encounter_id IS NULL THEN 'ORPHAN_ENCOUNTER'
         WHEN l.patient_id <> e.patient_id THEN 'PATIENT_MISMATCH'
         WHEN l.collected_at < e.admit_at THEN 'BEFORE_ENCOUNTER'
         WHEN l.collected_at > e.discharge_at THEN 'AFTER_DISCHARGE'
         ELSE 'MATCHED'
       END AS reconciliation_status
FROM clean_lab_results l
LEFT JOIN clean_encounters e ON e.encounter_id=l.encounter_id;

SELECT reconciliation_status, COUNT(*) AS lab_rows
FROM vw_lab_reconciliation GROUP BY reconciliation_status
ORDER BY reconciliation_status;

SELECT * FROM vw_lab_reconciliation
WHERE reconciliation_status <> 'MATCHED'
ORDER BY lab_id;

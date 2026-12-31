-- 08 | Reusable encounter-grain transformation. Aggregate child tables first to avoid fan-out.
USE healthcare_reliability;

CREATE OR REPLACE VIEW vw_encounter_summary AS
SELECT e.encounter_id, e.patient_id, p.full_name,
       e.provider_id, pr.provider_name, pr.specialty,
       e.encounter_type, e.insurance, e.admit_at, e.discharge_at, e.los_hours,
       e.total_billed,
       COALESCE(d.diagnosis_rows,0) AS diagnosis_rows,
       COALESCE(l.lab_rows,0) AS lab_rows,
       COALESCE(c.claim_rows,0) AS claim_rows,
       COALESCE(c.claim_billed,0.00) AS claim_billed,
       COALESCE(c.claim_allowed,0.00) AS claim_allowed,
       COALESCE(c.claim_paid,0.00) AS claim_paid
FROM clean_encounters e
LEFT JOIN clean_patients p ON p.patient_id=e.patient_id
LEFT JOIN clean_providers pr ON pr.provider_id=e.provider_id
LEFT JOIN (
  SELECT encounter_id, COUNT(*) AS diagnosis_rows FROM clean_diagnoses GROUP BY encounter_id
) d ON d.encounter_id=e.encounter_id
LEFT JOIN (
  SELECT encounter_id, COUNT(*) AS lab_rows FROM clean_lab_results GROUP BY encounter_id
) l ON l.encounter_id=e.encounter_id
LEFT JOIN (
  SELECT encounter_id, COUNT(*) AS claim_rows,
         SUM(billed_amount) AS claim_billed,
         SUM(allowed_amount) AS claim_allowed,
         SUM(paid_amount) AS claim_paid
  FROM clean_claims GROUP BY encounter_id
) c ON c.encounter_id=e.encounter_id;

SELECT * FROM vw_encounter_summary ORDER BY encounter_id LIMIT 25;

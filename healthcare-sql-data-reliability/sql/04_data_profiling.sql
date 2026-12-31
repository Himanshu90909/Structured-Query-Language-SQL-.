-- 04 | Basic source profiling before transformation.
USE healthcare_reliability;

SELECT 'patients' AS table_name, COUNT(*) AS row_count FROM raw_patients
UNION ALL SELECT 'providers', COUNT(*) FROM raw_providers
UNION ALL SELECT 'encounters', COUNT(*) FROM raw_encounters
UNION ALL SELECT 'diagnoses', COUNT(*) FROM raw_diagnoses
UNION ALL SELECT 'prescriptions', COUNT(*) FROM raw_prescriptions
UNION ALL SELECT 'lab_results', COUNT(*) FROM raw_lab_results
UNION ALL SELECT 'claims', COUNT(*) FROM raw_claims;

SELECT 'patients' AS table_name, SUM(NULLIF(TRIM(patient_id), '') IS NULL) AS blank_primary_keys FROM raw_patients
UNION ALL SELECT 'providers', SUM(NULLIF(TRIM(provider_id), '') IS NULL) FROM raw_providers
UNION ALL SELECT 'encounters', SUM(NULLIF(TRIM(encounter_id), '') IS NULL) FROM raw_encounters
UNION ALL SELECT 'diagnoses', SUM(NULLIF(TRIM(diagnosis_id), '') IS NULL) FROM raw_diagnoses
UNION ALL SELECT 'prescriptions', SUM(NULLIF(TRIM(prescription_id), '') IS NULL) FROM raw_prescriptions
UNION ALL SELECT 'lab_results', SUM(NULLIF(TRIM(lab_id), '') IS NULL) FROM raw_lab_results
UNION ALL SELECT 'claims', SUM(NULLIF(TRIM(claim_id), '') IS NULL) FROM raw_claims;

SELECT LOWER(TRIM(status)) AS claim_status, COUNT(*) AS claims
FROM raw_claims GROUP BY LOWER(TRIM(status)) ORDER BY claims DESC;

SELECT LOWER(TRIM(payer)) AS payer, COUNT(*) AS claims
FROM raw_claims GROUP BY LOWER(TRIM(payer)) ORDER BY claims DESC;

SELECT LOWER(TRIM(encounter_type)) AS encounter_type, COUNT(*) AS encounters
FROM raw_encounters GROUP BY LOWER(TRIM(encounter_type)) ORDER BY encounters DESC;

-- 06 | Return every duplicate occurrence after the first for each source primary key.
USE healthcare_reliability;

WITH ranked_keys AS (
  SELECT 'patients' AS table_name, TRIM(patient_id) AS record_key,
         ROW_NUMBER() OVER (PARTITION BY TRIM(patient_id) ORDER BY TRIM(patient_id)) AS row_num
  FROM raw_patients WHERE NULLIF(TRIM(patient_id),'') IS NOT NULL
  UNION ALL
  SELECT 'providers', TRIM(provider_id), ROW_NUMBER() OVER (PARTITION BY TRIM(provider_id) ORDER BY TRIM(provider_id))
  FROM raw_providers WHERE NULLIF(TRIM(provider_id),'') IS NOT NULL
  UNION ALL
  SELECT 'encounters', TRIM(encounter_id), ROW_NUMBER() OVER (PARTITION BY TRIM(encounter_id) ORDER BY TRIM(encounter_id))
  FROM raw_encounters WHERE NULLIF(TRIM(encounter_id),'') IS NOT NULL
  UNION ALL
  SELECT 'diagnoses', TRIM(diagnosis_id), ROW_NUMBER() OVER (PARTITION BY TRIM(diagnosis_id) ORDER BY TRIM(diagnosis_id))
  FROM raw_diagnoses WHERE NULLIF(TRIM(diagnosis_id),'') IS NOT NULL
  UNION ALL
  SELECT 'prescriptions', TRIM(prescription_id), ROW_NUMBER() OVER (PARTITION BY TRIM(prescription_id) ORDER BY TRIM(prescription_id))
  FROM raw_prescriptions WHERE NULLIF(TRIM(prescription_id),'') IS NOT NULL
  UNION ALL
  SELECT 'lab_results', TRIM(lab_id), ROW_NUMBER() OVER (PARTITION BY TRIM(lab_id) ORDER BY TRIM(lab_id))
  FROM raw_lab_results WHERE NULLIF(TRIM(lab_id),'') IS NOT NULL
  UNION ALL
  SELECT 'claims', TRIM(claim_id), ROW_NUMBER() OVER (PARTITION BY TRIM(claim_id) ORDER BY TRIM(claim_id))
  FROM raw_claims WHERE NULLIF(TRIM(claim_id),'') IS NOT NULL
)
SELECT table_name, record_key, row_num AS duplicate_occurrence
FROM ranked_keys WHERE row_num > 1
ORDER BY table_name, record_key, duplicate_occurrence;

-- 05 | Rebuild the current quality-issue snapshot from raw source rows.
USE healthcare_reliability;

CREATE TABLE IF NOT EXISTS data_quality_issues (
  issue_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  checked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  severity VARCHAR(10) NOT NULL,
  table_name VARCHAR(64) NOT NULL,
  record_key VARCHAR(255) NOT NULL,
  check_name VARCHAR(100) NOT NULL,
  issue_details VARCHAR(500) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
TRUNCATE TABLE data_quality_issues;

-- Required primary keys.
INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','patients',COALESCE(NULLIF(TRIM(patient_id),''),'<missing>'),'missing_primary_key','patient_id is blank' FROM raw_patients WHERE NULLIF(TRIM(patient_id),'') IS NULL
UNION ALL SELECT 'ERROR','providers',COALESCE(NULLIF(TRIM(provider_id),''),'<missing>'),'missing_primary_key','provider_id is blank' FROM raw_providers WHERE NULLIF(TRIM(provider_id),'') IS NULL
UNION ALL SELECT 'ERROR','encounters',COALESCE(NULLIF(TRIM(encounter_id),''),'<missing>'),'missing_primary_key','encounter_id is blank' FROM raw_encounters WHERE NULLIF(TRIM(encounter_id),'') IS NULL
UNION ALL SELECT 'ERROR','diagnoses',COALESCE(NULLIF(TRIM(diagnosis_id),''),'<missing>'),'missing_primary_key','diagnosis_id is blank' FROM raw_diagnoses WHERE NULLIF(TRIM(diagnosis_id),'') IS NULL
UNION ALL SELECT 'ERROR','prescriptions',COALESCE(NULLIF(TRIM(prescription_id),''),'<missing>'),'missing_primary_key','prescription_id is blank' FROM raw_prescriptions WHERE NULLIF(TRIM(prescription_id),'') IS NULL
UNION ALL SELECT 'ERROR','lab_results',COALESCE(NULLIF(TRIM(lab_id),''),'<missing>'),'missing_primary_key','lab_id is blank' FROM raw_lab_results WHERE NULLIF(TRIM(lab_id),'') IS NULL
UNION ALL SELECT 'ERROR','claims',COALESCE(NULLIF(TRIM(claim_id),''),'<missing>'),'missing_primary_key','claim_id is blank' FROM raw_claims WHERE NULLIF(TRIM(claim_id),'') IS NULL;

-- Duplicate primary keys.
INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','patients',TRIM(patient_id),'duplicate_primary_key','patient_id occurs more than once' FROM raw_patients WHERE NULLIF(TRIM(patient_id),'') IS NOT NULL GROUP BY TRIM(patient_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','providers',TRIM(provider_id),'duplicate_primary_key','provider_id occurs more than once' FROM raw_providers WHERE NULLIF(TRIM(provider_id),'') IS NOT NULL GROUP BY TRIM(provider_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','encounters',TRIM(encounter_id),'duplicate_primary_key','encounter_id occurs more than once' FROM raw_encounters WHERE NULLIF(TRIM(encounter_id),'') IS NOT NULL GROUP BY TRIM(encounter_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','diagnoses',TRIM(diagnosis_id),'duplicate_primary_key','diagnosis_id occurs more than once' FROM raw_diagnoses WHERE NULLIF(TRIM(diagnosis_id),'') IS NOT NULL GROUP BY TRIM(diagnosis_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','prescriptions',TRIM(prescription_id),'duplicate_primary_key','prescription_id occurs more than once' FROM raw_prescriptions WHERE NULLIF(TRIM(prescription_id),'') IS NOT NULL GROUP BY TRIM(prescription_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','lab_results',TRIM(lab_id),'duplicate_primary_key','lab_id occurs more than once' FROM raw_lab_results WHERE NULLIF(TRIM(lab_id),'') IS NOT NULL GROUP BY TRIM(lab_id) HAVING COUNT(*) > 1
UNION ALL SELECT 'ERROR','claims',TRIM(claim_id),'duplicate_primary_key','claim_id occurs more than once' FROM raw_claims WHERE NULLIF(TRIM(claim_id),'') IS NOT NULL GROUP BY TRIM(claim_id) HAVING COUNT(*) > 1;

-- Foreign-key/orphan checks (11 published relationships).
INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','encounters',TRIM(c.encounter_id),'orphan_patient','patient_id has no matching patient' FROM raw_encounters c LEFT JOIN raw_patients p ON TRIM(c.patient_id)=TRIM(p.patient_id) WHERE p.patient_id IS NULL
UNION ALL SELECT 'ERROR','encounters',TRIM(c.encounter_id),'orphan_provider','provider_id has no matching provider' FROM raw_encounters c LEFT JOIN raw_providers p ON TRIM(c.provider_id)=TRIM(p.provider_id) WHERE p.provider_id IS NULL
UNION ALL SELECT 'ERROR','diagnoses',TRIM(c.diagnosis_id),'orphan_encounter','encounter_id has no matching encounter' FROM raw_diagnoses c LEFT JOIN raw_encounters p ON TRIM(c.encounter_id)=TRIM(p.encounter_id) WHERE p.encounter_id IS NULL
UNION ALL SELECT 'ERROR','diagnoses',TRIM(c.diagnosis_id),'orphan_patient','patient_id has no matching patient' FROM raw_diagnoses c LEFT JOIN raw_patients p ON TRIM(c.patient_id)=TRIM(p.patient_id) WHERE p.patient_id IS NULL
UNION ALL SELECT 'ERROR','prescriptions',TRIM(c.prescription_id),'orphan_diagnosis','diagnosis_id has no matching diagnosis' FROM raw_prescriptions c LEFT JOIN raw_diagnoses p ON TRIM(c.diagnosis_id)=TRIM(p.diagnosis_id) WHERE p.diagnosis_id IS NULL
UNION ALL SELECT 'ERROR','prescriptions',TRIM(c.prescription_id),'orphan_encounter','encounter_id has no matching encounter' FROM raw_prescriptions c LEFT JOIN raw_encounters p ON TRIM(c.encounter_id)=TRIM(p.encounter_id) WHERE p.encounter_id IS NULL
UNION ALL SELECT 'ERROR','prescriptions',TRIM(c.prescription_id),'orphan_patient','patient_id has no matching patient' FROM raw_prescriptions c LEFT JOIN raw_patients p ON TRIM(c.patient_id)=TRIM(p.patient_id) WHERE p.patient_id IS NULL
UNION ALL SELECT 'ERROR','lab_results',TRIM(c.lab_id),'orphan_encounter','encounter_id has no matching encounter' FROM raw_lab_results c LEFT JOIN raw_encounters p ON TRIM(c.encounter_id)=TRIM(p.encounter_id) WHERE p.encounter_id IS NULL
UNION ALL SELECT 'ERROR','lab_results',TRIM(c.lab_id),'orphan_patient','patient_id has no matching patient' FROM raw_lab_results c LEFT JOIN raw_patients p ON TRIM(c.patient_id)=TRIM(p.patient_id) WHERE p.patient_id IS NULL
UNION ALL SELECT 'ERROR','claims',TRIM(c.claim_id),'orphan_encounter','encounter_id has no matching encounter' FROM raw_claims c LEFT JOIN raw_encounters p ON TRIM(c.encounter_id)=TRIM(p.encounter_id) WHERE p.encounter_id IS NULL
UNION ALL SELECT 'ERROR','claims',TRIM(c.claim_id),'orphan_patient','patient_id has no matching patient' FROM raw_claims c LEFT JOIN raw_patients p ON TRIM(c.patient_id)=TRIM(p.patient_id) WHERE p.patient_id IS NULL;

-- Lexically invalid identifiers and dates; source strings remain unchanged.
INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','patients',COALESCE(NULLIF(TRIM(patient_id),''),'<missing>'),'invalid_patient_id','patient_id must contain digits only' FROM raw_patients WHERE NULLIF(TRIM(patient_id),'') IS NOT NULL AND TRIM(patient_id) NOT REGEXP '^[0-9]+$'
UNION ALL SELECT 'ERROR','encounters',COALESCE(NULLIF(TRIM(encounter_id),''),'<missing>'),'invalid_encounter_id','encounter_id must contain digits only' FROM raw_encounters WHERE NULLIF(TRIM(encounter_id),'') IS NOT NULL AND TRIM(encounter_id) NOT REGEXP '^[0-9]+$'
UNION ALL SELECT 'ERROR','claims',COALESCE(NULLIF(TRIM(claim_id),''),'<missing>'),'invalid_claim_id','claim_id must contain digits only' FROM raw_claims WHERE NULLIF(TRIM(claim_id),'') IS NOT NULL AND TRIM(claim_id) NOT REGEXP '^[0-9]+$'
UNION ALL SELECT 'ERROR','patients',TRIM(patient_id),'invalid_date_of_birth','date_of_birth is missing or not YYYY-MM-DD' FROM raw_patients WHERE NULLIF(TRIM(date_of_birth),'') IS NULL OR STR_TO_DATE(TRIM(date_of_birth),'%Y-%m-%d') IS NULL
UNION ALL SELECT 'ERROR','patients',TRIM(patient_id),'invalid_registered_at','registered_at is missing or invalid' FROM raw_patients WHERE NULLIF(TRIM(registered_at),'') IS NULL OR STR_TO_DATE(TRIM(registered_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','encounters',TRIM(encounter_id),'invalid_admit_at','admit_at is missing or invalid' FROM raw_encounters WHERE NULLIF(TRIM(admit_at),'') IS NULL OR STR_TO_DATE(TRIM(admit_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','encounters',TRIM(encounter_id),'invalid_discharge_at','discharge_at is missing or invalid' FROM raw_encounters WHERE NULLIF(TRIM(discharge_at),'') IS NULL OR STR_TO_DATE(TRIM(discharge_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','diagnoses',TRIM(diagnosis_id),'invalid_diagnosed_at','diagnosed_at is missing or invalid' FROM raw_diagnoses WHERE NULLIF(TRIM(diagnosed_at),'') IS NULL OR STR_TO_DATE(TRIM(diagnosed_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','prescriptions',TRIM(prescription_id),'invalid_prescribed_at','prescribed_at is missing or invalid' FROM raw_prescriptions WHERE NULLIF(TRIM(prescribed_at),'') IS NULL OR STR_TO_DATE(TRIM(prescribed_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','lab_results',TRIM(lab_id),'invalid_collected_at','collected_at is missing or invalid' FROM raw_lab_results WHERE NULLIF(TRIM(collected_at),'') IS NULL OR STR_TO_DATE(TRIM(collected_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL SELECT 'ERROR','claims',TRIM(claim_id),'invalid_submitted_at','submitted_at is missing or invalid' FROM raw_claims WHERE NULLIF(TRIM(submitted_at),'') IS NULL OR STR_TO_DATE(TRIM(submitted_at),'%Y-%m-%d %H:%i:%s') IS NULL;

INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','claims',TRIM(claim_id),'invalid_paid_at','paid_at is present but invalid'
FROM raw_claims WHERE NULLIF(TRIM(paid_at),'') IS NOT NULL AND STR_TO_DATE(TRIM(paid_at),'%Y-%m-%d %H:%i:%s') IS NULL
UNION ALL
SELECT 'ERROR','claims',TRIM(claim_id),'invalid_denied_at','denied_at is present but invalid'
FROM raw_claims WHERE NULLIF(TRIM(denied_at),'') IS NOT NULL AND STR_TO_DATE(TRIM(denied_at),'%Y-%m-%d %H:%i:%s') IS NULL;

-- Encounter chronology and financial/business rules.
INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','encounters',TRIM(encounter_id),'discharge_before_admit','discharge_at precedes admit_at'
FROM raw_encounters WHERE STR_TO_DATE(TRIM(discharge_at),'%Y-%m-%d %H:%i:%s') < STR_TO_DATE(TRIM(admit_at),'%Y-%m-%d %H:%i:%s');

INSERT INTO data_quality_issues (severity, table_name, record_key, check_name, issue_details)
SELECT 'ERROR','claims',TRIM(claim_id),'invalid_claim_amount','claim amount is not a non-negative decimal'
FROM raw_claims
WHERE NULLIF(TRIM(billed_amount),'') IS NULL OR TRIM(billed_amount) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
   OR NULLIF(TRIM(allowed_amount),'') IS NULL OR TRIM(allowed_amount) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
   OR NULLIF(TRIM(paid_amount),'') IS NULL OR TRIM(paid_amount) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
UNION ALL
SELECT 'ERROR','claims',TRIM(claim_id),'paid_exceeds_allowed','paid_amount is greater than allowed_amount'
FROM raw_claims WHERE CAST(paid_amount AS DECIMAL(12,2)) > CAST(allowed_amount AS DECIMAL(12,2))
UNION ALL
SELECT 'ERROR','claims',TRIM(claim_id),'allowed_exceeds_billed','allowed_amount is greater than billed_amount'
FROM raw_claims WHERE CAST(allowed_amount AS DECIMAL(12,2)) > CAST(billed_amount AS DECIMAL(12,2))
UNION ALL
SELECT 'ERROR','claims',TRIM(claim_id),'denial_reason_missing','denied claim has no denial reason'
FROM raw_claims WHERE LOWER(TRIM(status))='denied' AND NULLIF(TRIM(denial_reason),'') IS NULL;

SELECT severity, table_name, check_name, COUNT(*) AS issue_count
FROM data_quality_issues GROUP BY severity, table_name, check_name
ORDER BY severity, table_name, check_name;
SELECT * FROM data_quality_issues ORDER BY table_name, check_name, record_key;

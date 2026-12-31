-- 02 | Raw landing tables preserve source values as text for auditability.
USE healthcare_reliability;

CREATE TABLE IF NOT EXISTS raw_patients (
  patient_id VARCHAR(255), full_name VARCHAR(255), sex VARCHAR(255),
  date_of_birth VARCHAR(255), insurance VARCHAR(255), city VARCHAR(255),
  region VARCHAR(255), country VARCHAR(255), street_address VARCHAR(255),
  postal_code VARCHAR(255), phone VARCHAR(255), registered_at VARCHAR(255),
  encounter_count VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_providers (
  provider_id VARCHAR(255), provider_name VARCHAR(255), specialty VARCHAR(255),
  npi VARCHAR(255), facility VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_encounters (
  encounter_id VARCHAR(255), patient_id VARCHAR(255), provider_id VARCHAR(255),
  patient_sex VARCHAR(255), insurance VARCHAR(255), admit_at VARCHAR(255),
  encounter_type VARCHAR(255), los_hours VARCHAR(255), discharge_at VARCHAR(255),
  diagnosis_count VARCHAR(255), total_billed VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_diagnoses (
  diagnosis_id VARCHAR(255), encounter_id VARCHAR(255), patient_id VARCHAR(255),
  patient_sex VARCHAR(255), diagnosed_at VARCHAR(255), icd10_code VARCHAR(255),
  description VARCHAR(255), category VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_prescriptions (
  prescription_id VARCHAR(255), diagnosis_id VARCHAR(255), encounter_id VARCHAR(255),
  patient_id VARCHAR(255), category VARCHAR(255), prescribed_at VARCHAR(255),
  drug VARCHAR(255), dose VARCHAR(255), dose_unit VARCHAR(255),
  frequency VARCHAR(255), days_supply VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_lab_results (
  lab_id VARCHAR(255), encounter_id VARCHAR(255), patient_id VARCHAR(255),
  collected_at VARCHAR(255), analyte VARCHAR(255), unit VARCHAR(255),
  value VARCHAR(255), ref_low VARCHAR(255), ref_high VARCHAR(255), flag VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS raw_claims (
  claim_id VARCHAR(255), encounter_id VARCHAR(255), patient_id VARCHAR(255),
  payer VARCHAR(255), encounter_type VARCHAR(255), submitted_at VARCHAR(255),
  billed_amount VARCHAR(255), allowed_ratio VARCHAR(255), allowed_amount VARCHAR(255),
  status VARCHAR(255), paid_at VARCHAR(255), denied_at VARCHAR(255),
  paid_amount VARCHAR(255), patient_responsibility VARCHAR(255), denial_reason VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

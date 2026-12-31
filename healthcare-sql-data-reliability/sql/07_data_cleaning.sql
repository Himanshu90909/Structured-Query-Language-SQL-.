-- 07 | Build typed clean tables. Raw landing tables are never updated or deleted.
USE healthcare_reliability;

DROP TABLE IF EXISTS clean_patients;
CREATE TABLE clean_patients AS
SELECT patient_id, full_name, sex, date_of_birth, insurance, city, region, country,
       street_address, postal_code, phone, registered_at, encounter_count
FROM (
  SELECT CAST(TRIM(patient_id) AS UNSIGNED) AS patient_id,
         NULLIF(TRIM(full_name),'') AS full_name,
         LOWER(NULLIF(TRIM(sex),'')) AS sex,
         STR_TO_DATE(NULLIF(TRIM(date_of_birth),''),'%Y-%m-%d') AS date_of_birth,
         LOWER(NULLIF(TRIM(insurance),'')) AS insurance,
         NULLIF(TRIM(city),'') AS city, NULLIF(TRIM(region),'') AS region,
         NULLIF(TRIM(country),'') AS country, NULLIF(TRIM(street_address),'') AS street_address,
         NULLIF(TRIM(postal_code),'') AS postal_code, NULLIF(TRIM(phone),'') AS phone,
         STR_TO_DATE(NULLIF(TRIM(registered_at),''),'%Y-%m-%d %H:%i:%s') AS registered_at,
         CAST(NULLIF(TRIM(encounter_count),'') AS UNSIGNED) AS encounter_count,
         ROW_NUMBER() OVER (PARTITION BY TRIM(patient_id) ORDER BY TRIM(patient_id)) AS rn
  FROM raw_patients WHERE TRIM(patient_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_providers;
CREATE TABLE clean_providers AS
SELECT provider_id, provider_name, specialty, npi, facility
FROM (
  SELECT CAST(TRIM(provider_id) AS UNSIGNED) AS provider_id,
         NULLIF(TRIM(provider_name),'') AS provider_name,
         LOWER(NULLIF(TRIM(specialty),'')) AS specialty,
         NULLIF(TRIM(npi),'') AS npi, NULLIF(TRIM(facility),'') AS facility,
         ROW_NUMBER() OVER (PARTITION BY TRIM(provider_id) ORDER BY TRIM(provider_id)) AS rn
  FROM raw_providers WHERE TRIM(provider_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_encounters;
CREATE TABLE clean_encounters AS
SELECT encounter_id, patient_id, provider_id, patient_sex, insurance, admit_at,
       encounter_type, los_hours, discharge_at, diagnosis_count, total_billed
FROM (
  SELECT CAST(TRIM(encounter_id) AS UNSIGNED) AS encounter_id,
         CAST(NULLIF(TRIM(patient_id),'') AS UNSIGNED) AS patient_id,
         CAST(NULLIF(TRIM(provider_id),'') AS UNSIGNED) AS provider_id,
         LOWER(NULLIF(TRIM(patient_sex),'')) AS patient_sex,
         LOWER(NULLIF(TRIM(insurance),'')) AS insurance,
         STR_TO_DATE(NULLIF(TRIM(admit_at),''),'%Y-%m-%d %H:%i:%s') AS admit_at,
         LOWER(NULLIF(TRIM(encounter_type),'')) AS encounter_type,
         CAST(NULLIF(TRIM(los_hours),'') AS DECIMAL(10,4)) AS los_hours,
         STR_TO_DATE(NULLIF(TRIM(discharge_at),''),'%Y-%m-%d %H:%i:%s') AS discharge_at,
         CAST(NULLIF(TRIM(diagnosis_count),'') AS UNSIGNED) AS diagnosis_count,
         CAST(NULLIF(TRIM(total_billed),'') AS DECIMAL(12,2)) AS total_billed,
         ROW_NUMBER() OVER (PARTITION BY TRIM(encounter_id) ORDER BY TRIM(encounter_id)) AS rn
  FROM raw_encounters WHERE TRIM(encounter_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_diagnoses;
CREATE TABLE clean_diagnoses AS
SELECT diagnosis_id, encounter_id, patient_id, patient_sex, diagnosed_at, icd10_code, description, category
FROM (
  SELECT CAST(TRIM(diagnosis_id) AS UNSIGNED) AS diagnosis_id,
         CAST(NULLIF(TRIM(encounter_id),'') AS UNSIGNED) AS encounter_id,
         CAST(NULLIF(TRIM(patient_id),'') AS UNSIGNED) AS patient_id,
         LOWER(NULLIF(TRIM(patient_sex),'')) AS patient_sex,
         STR_TO_DATE(NULLIF(TRIM(diagnosed_at),''),'%Y-%m-%d %H:%i:%s') AS diagnosed_at,
         UPPER(NULLIF(TRIM(icd10_code),'')) AS icd10_code,
         NULLIF(TRIM(description),'') AS description,
         LOWER(NULLIF(TRIM(category),'')) AS category,
         ROW_NUMBER() OVER (PARTITION BY TRIM(diagnosis_id) ORDER BY TRIM(diagnosis_id)) AS rn
  FROM raw_diagnoses WHERE TRIM(diagnosis_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_prescriptions;
CREATE TABLE clean_prescriptions AS
SELECT prescription_id, diagnosis_id, encounter_id, patient_id, category, prescribed_at,
       drug, dose, dose_unit, frequency, days_supply
FROM (
  SELECT CAST(TRIM(prescription_id) AS UNSIGNED) AS prescription_id,
         CAST(NULLIF(TRIM(diagnosis_id),'') AS UNSIGNED) AS diagnosis_id,
         CAST(NULLIF(TRIM(encounter_id),'') AS UNSIGNED) AS encounter_id,
         CAST(NULLIF(TRIM(patient_id),'') AS UNSIGNED) AS patient_id,
         LOWER(NULLIF(TRIM(category),'')) AS category,
         STR_TO_DATE(NULLIF(TRIM(prescribed_at),''),'%Y-%m-%d %H:%i:%s') AS prescribed_at,
         LOWER(NULLIF(TRIM(drug),'')) AS drug, NULLIF(TRIM(dose),'') AS dose,
         NULLIF(TRIM(dose_unit),'') AS dose_unit, LOWER(NULLIF(TRIM(frequency),'')) AS frequency,
         CAST(NULLIF(TRIM(days_supply),'') AS UNSIGNED) AS days_supply,
         ROW_NUMBER() OVER (PARTITION BY TRIM(prescription_id) ORDER BY TRIM(prescription_id)) AS rn
  FROM raw_prescriptions WHERE TRIM(prescription_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_lab_results;
CREATE TABLE clean_lab_results AS
SELECT lab_id, encounter_id, patient_id, collected_at, analyte, unit, result_value, ref_low, ref_high, flag
FROM (
  SELECT CAST(TRIM(lab_id) AS UNSIGNED) AS lab_id,
         CAST(NULLIF(TRIM(encounter_id),'') AS UNSIGNED) AS encounter_id,
         CAST(NULLIF(TRIM(patient_id),'') AS UNSIGNED) AS patient_id,
         STR_TO_DATE(NULLIF(TRIM(collected_at),''),'%Y-%m-%d %H:%i:%s') AS collected_at,
         NULLIF(TRIM(analyte),'') AS analyte, NULLIF(TRIM(unit),'') AS unit,
         CAST(NULLIF(TRIM(value),'') AS DECIMAL(12,4)) AS result_value,
         CAST(NULLIF(TRIM(ref_low),'') AS DECIMAL(12,4)) AS ref_low,
         CAST(NULLIF(TRIM(ref_high),'') AS DECIMAL(12,4)) AS ref_high,
         LOWER(NULLIF(TRIM(flag),'')) AS flag,
         ROW_NUMBER() OVER (PARTITION BY TRIM(lab_id) ORDER BY TRIM(lab_id)) AS rn
  FROM raw_lab_results WHERE TRIM(lab_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

DROP TABLE IF EXISTS clean_claims;
CREATE TABLE clean_claims AS
SELECT claim_id, encounter_id, patient_id, payer, encounter_type, submitted_at,
       billed_amount, allowed_ratio, allowed_amount, status, paid_at, denied_at,
       paid_amount, patient_responsibility, denial_reason
FROM (
  SELECT CAST(TRIM(claim_id) AS UNSIGNED) AS claim_id,
         CAST(NULLIF(TRIM(encounter_id),'') AS UNSIGNED) AS encounter_id,
         CAST(NULLIF(TRIM(patient_id),'') AS UNSIGNED) AS patient_id,
         LOWER(NULLIF(TRIM(payer),'')) AS payer,
         LOWER(NULLIF(TRIM(encounter_type),'')) AS encounter_type,
         STR_TO_DATE(NULLIF(TRIM(submitted_at),''),'%Y-%m-%d %H:%i:%s') AS submitted_at,
         CAST(NULLIF(TRIM(billed_amount),'') AS DECIMAL(12,2)) AS billed_amount,
         CAST(NULLIF(TRIM(allowed_ratio),'') AS DECIMAL(8,4)) AS allowed_ratio,
         CAST(NULLIF(TRIM(allowed_amount),'') AS DECIMAL(12,2)) AS allowed_amount,
         LOWER(NULLIF(TRIM(status),'')) AS status,
         STR_TO_DATE(NULLIF(TRIM(paid_at),''),'%Y-%m-%d %H:%i:%s') AS paid_at,
         STR_TO_DATE(NULLIF(TRIM(denied_at),''),'%Y-%m-%d %H:%i:%s') AS denied_at,
         CAST(NULLIF(TRIM(paid_amount),'') AS DECIMAL(12,2)) AS paid_amount,
         CAST(NULLIF(TRIM(patient_responsibility),'') AS DECIMAL(12,2)) AS patient_responsibility,
         LOWER(NULLIF(TRIM(denial_reason),'')) AS denial_reason,
         ROW_NUMBER() OVER (PARTITION BY TRIM(claim_id) ORDER BY TRIM(claim_id)) AS rn
  FROM raw_claims WHERE TRIM(claim_id) REGEXP '^[0-9]+$'
) s WHERE rn=1;

# Database schema

The raw landing layer mirrors the exact CSV headers and stores every value as `VARCHAR(255)` so source strings remain auditable. The `clean_*` layer converts identifiers and measures to numeric types, timestamps to `DATE`/`DATETIME`, trims whitespace, standardizes selected categories to lowercase, and keeps postal codes/NPI values as text to preserve formatting.

| Table | Primary key | Notable fields |
|---|---|---|
| patients | patient_id | name, sex, date_of_birth, insurance, postal_code, registered_at, encounter_count |
| providers | provider_id | provider_name, specialty, npi, facility |
| encounters | encounter_id | patient_id, provider_id, admit_at, discharge_at, encounter_type, los_hours, total_billed |
| diagnoses | diagnosis_id | encounter_id, patient_id, diagnosed_at, icd10_code, category |
| prescriptions | prescription_id | diagnosis_id, encounter_id, patient_id, prescribed_at, drug, dose |
| lab_results | lab_id | encounter_id, patient_id, collected_at, analyte, value, ref_low, ref_high, flag |
| claims | claim_id | encounter_id, patient_id, payer, submitted_at, billed_amount, allowed_amount, paid_amount, status, denial_reason |

## Relationships checked

- `encounters.patient_id → patients.patient_id`
- `encounters.provider_id → providers.provider_id`
- `diagnoses.encounter_id → encounters.encounter_id`
- `diagnoses.patient_id → patients.patient_id`
- `prescriptions.diagnosis_id → diagnoses.diagnosis_id`
- `prescriptions.encounter_id → encounters.encounter_id`
- `prescriptions.patient_id → patients.patient_id`
- `lab_results.encounter_id → encounters.encounter_id`
- `lab_results.patient_id → patients.patient_id`
- `claims.encounter_id → encounters.encounter_id`
- `claims.patient_id → patients.patient_id`

These relationships are validated with SQL joins before clean reporting. Physical foreign-key constraints are not added to the raw layer: the project should retain and report bad source references rather than reject an import.

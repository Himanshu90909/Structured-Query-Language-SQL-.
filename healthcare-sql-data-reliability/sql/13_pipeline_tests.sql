-- 13 | Lightweight smoke tests. A FAIL means investigate the listed check before trusting reports.
USE healthcare_reliability;

SELECT 'no recorded ERROR data-quality issues' AS test_name,
       IF(COUNT(*)=0,'PASS','FAIL') AS result, COUNT(*) AS failing_rows
FROM data_quality_issues WHERE severity='ERROR';

SELECT 'no lab reconciliation exceptions' AS test_name,
       IF(COUNT(*)=0,'PASS','FAIL') AS result, COUNT(*) AS failing_rows
FROM vw_lab_reconciliation WHERE reconciliation_status <> 'MATCHED';

SELECT 'no claim reconciliation exceptions' AS test_name,
       IF(COUNT(*)=0,'PASS','FAIL') AS result, COUNT(*) AS failing_rows
FROM vw_claim_reconciliation WHERE reconciliation_status <> 'RECONCILED';

SELECT 'clean patient keys are unique' AS test_name,
       IF(COUNT(*)=0,'PASS','FAIL') AS result, COUNT(*) AS duplicate_keys
FROM (SELECT patient_id FROM clean_patients GROUP BY patient_id HAVING COUNT(*)>1) d
UNION ALL
SELECT 'clean encounter keys are unique',
       IF(COUNT(*)=0,'PASS','FAIL'), COUNT(*)
FROM (SELECT encounter_id FROM clean_encounters GROUP BY encounter_id HAVING COUNT(*)>1) d;

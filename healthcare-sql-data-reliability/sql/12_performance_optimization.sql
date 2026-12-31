-- 12 | Add common join/filter indexes only when absent, then inspect query plans.
USE healthcare_reliability;

DROP PROCEDURE IF EXISTS ensure_project_index;
DELIMITER $$
CREATE PROCEDURE ensure_project_index(
  IN p_table VARCHAR(64), IN p_index VARCHAR(64), IN p_ddl TEXT
)
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name=p_table AND index_name=p_index
  ) THEN
    SET @index_ddl=p_ddl;
    PREPARE index_stmt FROM @index_ddl;
    EXECUTE index_stmt;
    DEALLOCATE PREPARE index_stmt;
  END IF;
END$$
DELIMITER ;

CALL ensure_project_index('clean_encounters','idx_encounters_patient_admit',
  'CREATE INDEX idx_encounters_patient_admit ON clean_encounters (patient_id, admit_at)');
CALL ensure_project_index('clean_encounters','idx_encounters_provider',
  'CREATE INDEX idx_encounters_provider ON clean_encounters (provider_id)');
CALL ensure_project_index('clean_diagnoses','idx_diagnoses_encounter',
  'CREATE INDEX idx_diagnoses_encounter ON clean_diagnoses (encounter_id)');
CALL ensure_project_index('clean_lab_results','idx_labs_encounter_collected',
  'CREATE INDEX idx_labs_encounter_collected ON clean_lab_results (encounter_id, collected_at)');
CALL ensure_project_index('clean_claims','idx_claims_payer_status',
  'CREATE INDEX idx_claims_payer_status ON clean_claims (payer, status)');
CALL ensure_project_index('clean_claims','idx_claims_encounter',
  'CREATE INDEX idx_claims_encounter ON clean_claims (encounter_id)');
CALL ensure_project_index('clean_prescriptions','idx_prescriptions_encounter',
  'CREATE INDEX idx_prescriptions_encounter ON clean_prescriptions (encounter_id)');
DROP PROCEDURE ensure_project_index;

-- Compare plans before/after indexes; inspect chosen key and estimated rows.
EXPLAIN SELECT encounter_id, admit_at, los_hours
FROM clean_encounters WHERE patient_id=8 AND admit_at >= '2025-01-01';

EXPLAIN SELECT payer, COUNT(*)
FROM clean_claims WHERE payer='commercial' AND status='denied'
GROUP BY payer;

EXPLAIN SELECT lab_id, collected_at, analyte
FROM clean_lab_results WHERE encounter_id=22 ORDER BY collected_at;

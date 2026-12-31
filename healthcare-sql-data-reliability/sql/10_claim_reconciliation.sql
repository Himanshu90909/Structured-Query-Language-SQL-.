-- 10 | Reconcile claims to encounters and apply billed/allowed/paid business rules.
USE healthcare_reliability;

CREATE OR REPLACE VIEW vw_claim_reconciliation AS
SELECT c.claim_id, c.encounter_id, c.patient_id, c.payer, c.status,
       c.billed_amount, c.allowed_amount, c.paid_amount,
       c.patient_responsibility, c.denial_reason,
       c.billed_amount-c.allowed_amount AS contractual_adjustment,
       c.allowed_amount-c.paid_amount AS payer_balance,
       e.patient_id AS encounter_patient_id,
       CASE
         WHEN e.encounter_id IS NULL THEN 'ORPHAN_ENCOUNTER'
         WHEN c.patient_id <> e.patient_id THEN 'PATIENT_MISMATCH'
         WHEN c.paid_amount < 0 THEN 'INVALID_NEGATIVE_PAYMENT'
         WHEN c.allowed_amount > c.billed_amount THEN 'ALLOWED_EXCEEDS_BILLED'
         WHEN c.paid_amount > c.allowed_amount THEN 'PAID_EXCEEDS_ALLOWED'
         WHEN c.status='denied' AND c.denial_reason IS NULL THEN 'DENIAL_REASON_MISSING'
         WHEN c.status='paid' AND c.paid_at IS NULL THEN 'PAID_WITHOUT_PAID_DATE'
         ELSE 'RECONCILED'
       END AS reconciliation_status
FROM clean_claims c
LEFT JOIN clean_encounters e ON e.encounter_id=c.encounter_id;

SELECT reconciliation_status, COUNT(*) AS claim_rows,
       ROUND(SUM(billed_amount),2) AS billed_total,
       ROUND(SUM(allowed_amount),2) AS allowed_total,
       ROUND(SUM(paid_amount),2) AS paid_total
FROM vw_claim_reconciliation
GROUP BY reconciliation_status ORDER BY reconciliation_status;

SELECT * FROM vw_claim_reconciliation
WHERE reconciliation_status <> 'RECONCILED'
ORDER BY claim_id;

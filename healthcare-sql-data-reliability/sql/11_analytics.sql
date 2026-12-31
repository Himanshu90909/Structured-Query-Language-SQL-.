-- 11 | SQL-only reporting queries. Run after clean tables and views are built.
USE healthcare_reliability;

-- Denial rate and net paid amounts by payer.
SELECT payer, COUNT(*) AS claim_count,
       SUM(status='denied') AS denied_claims,
       ROUND(100.0*SUM(status='denied')/NULLIF(COUNT(*),0),2) AS denial_rate_pct,
       ROUND(SUM(billed_amount),2) AS billed,
       ROUND(SUM(allowed_amount),2) AS allowed,
       ROUND(SUM(paid_amount),2) AS paid
FROM clean_claims GROUP BY payer ORDER BY denial_rate_pct DESC, claim_count DESC;

-- Most common denial reasons within each payer (window function).
WITH denial_reason_counts AS (
  SELECT payer, denial_reason, COUNT(*) AS denials,
         ROW_NUMBER() OVER (PARTITION BY payer ORDER BY COUNT(*) DESC, denial_reason) AS reason_rank
  FROM clean_claims WHERE status='denied'
  GROUP BY payer, denial_reason
)
SELECT payer, denial_reason, denials FROM denial_reason_counts
WHERE reason_rank=1 ORDER BY denials DESC, payer;

-- Average stay by diagnosis category. Aggregate diagnoses to encounter grain first.
SELECT d.category, COUNT(DISTINCT d.encounter_id) AS encounters,
       ROUND(AVG(e.los_hours)/24,2) AS avg_length_of_stay_days
FROM clean_diagnoses d JOIN clean_encounters e ON e.encounter_id=d.encounter_id
GROUP BY d.category ORDER BY avg_length_of_stay_days DESC;

-- Lab abnormality rate by analyte and flag.
SELECT analyte, COUNT(*) AS lab_results,
       SUM(flag IN ('high','low')) AS abnormal_results,
       ROUND(100.0*SUM(flag IN ('high','low'))/NULLIF(COUNT(*),0),2) AS abnormal_pct
FROM clean_lab_results GROUP BY analyte ORDER BY abnormal_pct DESC, lab_results DESC;

-- Monthly lab volume; useful for seasonality and sudden-change review.
SELECT DATE_FORMAT(collected_at,'%Y-%m') AS collection_month,
       COUNT(*) AS lab_results, COUNT(DISTINCT encounter_id) AS encounters
FROM clean_lab_results GROUP BY DATE_FORMAT(collected_at,'%Y-%m')
ORDER BY collection_month;

-- Provider workload quintile using NTILE; inspect concentration at the top.
WITH provider_volume AS (
  SELECT p.provider_id, p.provider_name, p.specialty, COUNT(e.encounter_id) AS encounters
  FROM clean_providers p LEFT JOIN clean_encounters e ON e.provider_id=p.provider_id
  GROUP BY p.provider_id, p.provider_name, p.specialty
), ranked AS (
  SELECT provider_volume.*,
         NTILE(5) OVER (ORDER BY encounters DESC, provider_id) AS workload_quintile
  FROM provider_volume
)
SELECT workload_quintile, COUNT(*) AS providers,
       SUM(encounters) AS encounters, ROUND(AVG(encounters),1) AS avg_encounters
FROM ranked GROUP BY workload_quintile ORDER BY workload_quintile;

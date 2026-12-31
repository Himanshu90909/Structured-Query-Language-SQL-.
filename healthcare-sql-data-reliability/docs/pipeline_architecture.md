# Pipeline architecture

```text
Seven source CSVs
      │  LOAD DATA LOCAL INFILE
      ▼
raw_* landing tables (text-preserving, source-aligned)
      ├── profiling queries
      ├── data_quality_issues snapshot (keys, dates, joins, business rules)
      ├── duplicate detection (ROW_NUMBER)
      ▼
clean_* typed tables (trimmed, standardized, valid-key rows)
      ├── vw_encounter_summary (pre-aggregated child data)
      ├── vw_lab_reconciliation (lab ↔ encounter + patient/timing)
      └── vw_claim_reconciliation (claim ↔ encounter + billed/allowed/paid)
               │
               ├── payer / denial analysis
               ├── length-of-stay analysis
               ├── lab abnormality and monthly volume analysis
               └── provider workload and EXPLAIN plan review
```

## Design decisions

1. **Raw before clean:** every original CSV field lands as text; cleaning never overwrites it.
2. **Profile before transformation:** the validation snapshot is built from raw records so conversion cannot hide malformed values.
3. **Explicit exceptions:** missing/duplicate keys, orphans, invalid dates, and claims-rule failures receive a table, record key, check name, and severity.
4. **Conservative clean layer:** blank/non-numeric primary keys are excluded, duplicate primary keys retain one deterministic row, and all omitted source records remain available in raw tables and issue output.
5. **Correct grain:** child tables are aggregated to encounter grain before joining so diagnoses/labs/claims do not multiply encounter totals.
6. **Local demonstration only:** use the included synthetic dataset; never run this sample pipeline against a production healthcare database.

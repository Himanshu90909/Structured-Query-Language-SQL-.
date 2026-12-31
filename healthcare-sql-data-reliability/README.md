# Healthcare Data Reliability & Reconciliation Pipeline — MySQL

An end-to-end, SQL-first portfolio project that loads a public synthetic hospital dataset into MySQL, preserves source rows, profiles and validates data, creates typed clean tables, reconciles laboratory and claims records, and produces reusable reporting queries.

> **Scope:** This is a data-engineering demonstration, not a clinical system. The bundled dataset is synthetic; do not use this project with real patient data or for clinical decisions.

## What it demonstrates

- MySQL 8: database and table design, `LOAD DATA LOCAL INFILE`, joins, `CASE`, CTEs, window functions, views, stored procedures, transactions concepts, indexes, and `EXPLAIN`.
- Data quality: missing and duplicate keys, invalid dates/numbers, orphan references, inconsistent patient/encounter links, and financial rule checks.
- Reconciliation: lab-to-encounter and claim-to-encounter matching, plus billed/allowed/paid amount checks.
- Repeatability: source tables are retained as text; validation is re-runnable; cleaning builds typed tables without editing raw records.

## Repository layout

```text
healthcare-sql-data-reliability/
├── README.md
├── dataset/                 # Seven supplied synthetic CSVs + integrity certificate
├── sql/                     # Ordered MySQL pipeline scripts
├── docs/                    # Schema and architecture
└── reports/                 # Query-driven report definitions and interpretation guides
```

## Dataset

The included CC0 sample from [Misata Studio — Hospital encounters, diagnoses and claims](https://www.misata.studio/datasets/hospital-encounters-claims) contains 39,946 synthetic rows across patients, providers, encounters, diagnoses, prescriptions, lab results, and claims. The publisher's integrity certificate is included at `dataset/INTEGRITY.txt`. It reports 19 structural checks passing for the source files; the SQL in this project independently re-runs relevant checks after import. See `dataset/README.md` for license and provenance.

## Requirements

- MySQL Server 8.0 or newer.
- MySQL command-line client.
- `LOCAL INFILE` enabled for the client/server connection. The project uses it only to load the bundled CSVs into this local demonstration database.

## Run the pipeline

Open a terminal at the repository root (the parent of this project folder) so the relative `healthcare-sql-data-reliability/dataset/...` file paths resolve, then run:

```bash
mysql --local-infile=1 -u YOUR_USER -p < healthcare-sql-data-reliability/sql/run_pipeline.sql
```

Enter your own local MySQL password when prompted. The scripts create/use a database named `healthcare_reliability`. `sql/run_pipeline.sql` calls the numbered scripts in order. The loader truncates only this project's `raw_*` tables before reloading the bundled sample, so repeated runs do not append duplicate source rows. Do not point the scripts at a production database.

If your server disables local infile, enable it only for this local import using your MySQL server/client configuration, then disable it again if your environment requires that policy. Do not place credentials in the repository or SQL files.

## Pipeline stages

1. Create the project database and raw landing tables.
2. Load all seven CSV files while retaining source fields as text.
3. Profile row counts, blank keys, and selected categorical values.
4. Record a current snapshot of data-quality findings.
5. Detect duplicate keys with `ROW_NUMBER()`.
6. Create typed, trimmed, standardized `clean_*` tables; invalid or duplicate primary keys are excluded from clean tables but remain in raw tables and are reported.
7. Build encounter summary and reconciliation views.
8. Run claim/lab reconciliation and analytics queries.
9. Add repeatable indexes, inspect plans with `EXPLAIN`, and run smoke tests.

## Outputs to inspect

- `sql/05_data_validation.sql`: writes findings to `healthcare_reliability.data_quality_issues` and prints the issue summary/details.
- `sql/09_lab_reconciliation.sql` and `sql/10_claim_reconciliation.sql`: print reconciliation statuses and exception rows.
- `sql/11_analytics.sql`: payer denial, length-of-stay, lab abnormality, monthly volume, and provider workload analyses.
- `sql/13_pipeline_tests.sql`: reports PASS/FAIL checks based on the imported data.

The reports in `reports/` explain how to interpret those query outputs; they intentionally do not claim results from a MySQL run that has not been performed in your environment.

## Re-running and changing the dataset

Raw reload replaces rows only in this project's raw tables. Run the complete pipeline after changing source files so clean tables and reports are rebuilt from the new input. Keep the CSV headers aligned with the `LOAD DATA` column order in `sql/03_load_data.sql`.

## Attribution and license

The bundled dataset is CC0 1.0. Its source states that it is fully synthetic and contains no real patient records. This project uses that sample as a learning fixture; dataset provenance and its integrity certificate are retained in `dataset/`.

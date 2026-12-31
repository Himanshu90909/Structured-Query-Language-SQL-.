-- Run from the repository root with:
-- mysql --local-infile=1 -u YOUR_USER -p < healthcare-sql-data-reliability/sql/run_pipeline.sql
SOURCE healthcare-sql-data-reliability/sql/01_create_database.sql;
SOURCE healthcare-sql-data-reliability/sql/02_create_raw_tables.sql;
SOURCE healthcare-sql-data-reliability/sql/03_load_data.sql;
SOURCE healthcare-sql-data-reliability/sql/04_data_profiling.sql;
SOURCE healthcare-sql-data-reliability/sql/05_data_validation.sql;
SOURCE healthcare-sql-data-reliability/sql/06_duplicate_detection.sql;
SOURCE healthcare-sql-data-reliability/sql/07_data_cleaning.sql;
SOURCE healthcare-sql-data-reliability/sql/08_data_transformation.sql;
SOURCE healthcare-sql-data-reliability/sql/09_lab_reconciliation.sql;
SOURCE healthcare-sql-data-reliability/sql/10_claim_reconciliation.sql;
SOURCE healthcare-sql-data-reliability/sql/11_analytics.sql;
SOURCE healthcare-sql-data-reliability/sql/12_performance_optimization.sql;
SOURCE healthcare-sql-data-reliability/sql/13_pipeline_tests.sql;

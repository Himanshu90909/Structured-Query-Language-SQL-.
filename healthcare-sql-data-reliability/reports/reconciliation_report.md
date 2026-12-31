# Reconciliation report guide

Run `sql/09_lab_reconciliation.sql` and `sql/10_claim_reconciliation.sql` after the clean tables and views are built.

## Laboratory reconciliation

Review counts by `reconciliation_status` in `vw_lab_reconciliation`. Exceptions identify orphan encounter references, patient mismatches, collection before admission, or collection after discharge. Validate timestamp conventions and source-system rules before treating a timing exception as a true defect.

## Claims reconciliation

Review counts and totals by `reconciliation_status` in `vw_claim_reconciliation`. The view calculates contractual adjustment (`billed - allowed`) and payer balance (`allowed - paid`) and flags missing encounter matches, patient mismatches, negative payments, allowed amounts above billed amounts, payments above allowed amounts, missing denial reasons, and paid claims without a paid date.

## Reporting cautions

A reconciliation flag is an investigation cue, not proof of fraud or a final accounting conclusion. Confirm payer contract rules and source definitions before operational use. The sample is synthetic and is not suitable for real claims processing.

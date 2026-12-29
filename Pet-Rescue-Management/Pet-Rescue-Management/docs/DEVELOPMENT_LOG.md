# Development log

## Initial repository setup

- Reorganized the MySQL schema and seed scripts into a predictable import sequence.
- Preserved the original group query drafts under `source/group-query-drafts/`.
- Created portfolio-facing query files grouped by business area and translated common SQL Server constructs to MySQL syntax.
- Added a starter validation script for row counts, orphan references and future-dated records.
- Added setup documentation and explicit attribution to the original group assignment.

## Pending verification

- Run the full import on MySQL 8.0.16+ from an empty database.
- Execute each query and inspect results; syntax conversion alone is not proof of correctness.
- Confirm any assumptions in the validation checks against the business rules.

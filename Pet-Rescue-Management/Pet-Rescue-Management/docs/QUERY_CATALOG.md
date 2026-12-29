# Query catalog

The portfolio-facing query file contains five selected examples, ordered from
basic retrieval to more advanced analysis:

| Query | SQL concepts | Business use |
|---|---|---|
| Q1 | `WHERE`, `ORDER BY` | Find employees currently working at the center |
| Q2 | `LEFT JOIN`, `GROUP BY`, `HAVING`, aggregate | Monitor shelter-area occupancy |
| Q3 | Correlated `NOT EXISTS` | Find pets without an active care assignment |
| Q4 | Nested query, derived table, aggregate | Identify breeds with above-average adoption interest |
| Q5 | Derived table, `DENSE_RANK()` | Rank active care staff by current workload |

Run the complete file against `TrungTamCuuTroThuCung_V3`. Result screenshots
must be captured from a real MySQL session; none are fabricated in this repo.

The five original member query drafts are retained in
`source/group-query-drafts/`. Earlier converted drafts are retained in
`source/converted-query-drafts/` for traceability, not presented as the
canonical, verified query set.

# Responses to Arpit's Questions (CS 6550)

## 1) "Are you using a different SQL than Microsoft SQL? Is that okay?"

Yes. This repository uses **PostgreSQL**, not Microsoft SQL Server.

For this assignment request, that is acceptable because PostgreSQL provides native execution-plan support through:

- `EXPLAIN`
- `EXPLAIN ANALYZE`
- `EXPLAIN (ANALYZE, VERBOSE, BUFFERS, FORMAT JSON)`

These are built into PostgreSQL (no third-party query-plan tool required).

## 2) "Can you run the same query on the big database and send me the results?"

Yes. The same query was executed on both databases:

- `cs6550` (small dataset)
- `cs6550big` (large dataset)

Result counts for the exact same query:

- `cs6550`: **9 rows** (`artifacts/comparison/query_rowcount_cs6550.txt`)
- `cs6550big`: **0 rows** (`artifacts/comparison/query_rowcount_cs6550big.txt`)

## 3) "Where are the results in the GitHub repository?"

Primary comparison outputs are in:

- `artifacts/comparison/execution_plan_cs6550.txt`
- `artifacts/comparison/execution_plan_cs6550big.txt`
- `artifacts/comparison/execution_plan_cs6550.json`
- `artifacts/comparison/execution_plan_cs6550big.json`
- `artifacts/comparison/execution_plan_cs6550.svg`
- `artifacts/comparison/execution_plan_cs6550big.svg`
- `artifacts/comparison/query_rowcount_cs6550.txt`
- `artifacts/comparison/query_rowcount_cs6550big.txt`

Narrative analysis is in:

- `docs/cs6550_vs_cs6550big_execution_plan.md`

## 4) "Can you see any difference in the query execution plan in the big database?"

**Yes — there are clear differences between `cs6550` and `cs6550big`.**

Observed differences:

1. **Access path for `takes` changes.**
   - `cs6550`: planner uses a sequential scan on `takes`.
   - `cs6550big`: planner uses bitmap index + bitmap heap access for `takes`.

2. **I/O and runtime are significantly higher on `cs6550big`.**
   - Buffer usage is much larger in the big dataset plan.
   - Execution time is longer on `cs6550big`.

3. **Same SQL, different plan choices due to data scale/selectivity.**
   - The optimizer cost model picks different operators because row counts and cardinalities differ across the two datasets.

## PostgreSQL-native commands used

```bash
pg_ctlcluster 16 main start
runuser -u postgres -- createdb cs6550
runuser -u postgres -- createdb cs6550big
runuser -u postgres -- psql -d cs6550 -f DDL.sql
runuser -u postgres -- psql -d cs6550 -f smallRelationsInsertFile.sql
runuser -u postgres -- psql -d cs6550big -f DDL.sql
runuser -u postgres -- psql -d cs6550big -f largeRelationsInsertFile.sql
runuser -u postgres -- psql -d cs6550 -f scripts/run_explain_plan.sql > artifacts/comparison/execution_plan_cs6550.txt
runuser -u postgres -- psql -d cs6550big -f scripts/run_explain_plan.sql > artifacts/comparison/execution_plan_cs6550big.txt
runuser -u postgres -- psql -d cs6550 -At -f scripts/run_explain_plan_json.sql > artifacts/comparison/execution_plan_cs6550.json
runuser -u postgres -- psql -d cs6550big -At -f scripts/run_explain_plan_json.sql > artifacts/comparison/execution_plan_cs6550big.json
python3 scripts/generate_execution_plan_svg.py --input artifacts/comparison/execution_plan_cs6550.json --dot artifacts/comparison/execution_plan_cs6550.dot --svg artifacts/comparison/execution_plan_cs6550.svg
python3 scripts/generate_execution_plan_svg.py --input artifacts/comparison/execution_plan_cs6550big.json --dot artifacts/comparison/execution_plan_cs6550big.dot --svg artifacts/comparison/execution_plan_cs6550big.svg
```

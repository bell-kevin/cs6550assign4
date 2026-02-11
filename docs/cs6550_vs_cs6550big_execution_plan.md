# CS6550 vs CS6550Big: PostgreSQL execution plan comparison

This run uses PostgreSQL's native `EXPLAIN (ANALYZE, VERBOSE, BUFFERS, FORMAT JSON)` for both databases.

## Query used

```sql
SELECT s.id, s.name AS student_name, c.title AS course_title, i.name AS instructor_name, t.grade
FROM student s
JOIN takes t ON s.id = t.id
JOIN section sec ON t.course_id = sec.course_id AND t.sec_id = sec.sec_id AND t.semester = sec.semester AND t.year = sec.year
JOIN course c ON sec.course_id = c.course_id
JOIN teaches tch ON sec.course_id = tch.course_id AND sec.sec_id = tch.sec_id AND sec.semester = tch.semester AND sec.year = tch.year
JOIN instructor i ON tch.id = i.id
WHERE s.dept_name = 'Comp. Sci.'
  AND t.grade IN ('A','A-','B+')
  AND sec.year >= 2017
ORDER BY s.name, sec.year DESC, c.title;
```

## Commands run

```bash
runuser -u postgres -- psql -d cs6550 -f scripts/run_explain_plan.sql > artifacts/comparison/execution_plan_cs6550.txt
runuser -u postgres -- psql -d cs6550big -f scripts/run_explain_plan.sql > artifacts/comparison/execution_plan_cs6550big.txt
runuser -u postgres -- psql -d cs6550 -At -f scripts/run_explain_plan_json.sql > artifacts/comparison/execution_plan_cs6550.json
runuser -u postgres -- psql -d cs6550big -At -f scripts/run_explain_plan_json.sql > artifacts/comparison/execution_plan_cs6550big.json
python3 scripts/generate_execution_plan_svg.py --input artifacts/comparison/execution_plan_cs6550.json --dot artifacts/comparison/execution_plan_cs6550.dot --svg artifacts/comparison/execution_plan_cs6550.svg
python3 scripts/generate_execution_plan_svg.py --input artifacts/comparison/execution_plan_cs6550big.json --dot artifacts/comparison/execution_plan_cs6550big.dot --svg artifacts/comparison/execution_plan_cs6550big.svg
```

## Query result comparison

- `cs6550` returned **9 rows** (`artifacts/comparison/query_rowcount_cs6550.txt`).
- `cs6550big` returned **0 rows** (`artifacts/comparison/query_rowcount_cs6550big.txt`).

## Plan summary comparison

| Database | Top node | Key difference | Execution time |
|---|---|---|---|
| `cs6550` | `Sort` over nested loops | Uses `Seq Scan` on `takes` for grade filter and `Materialize` for matching students | `Execution Time: 1.415 ms` |
| `cs6550big` | `Sort` over nested loops | Uses `Bitmap Heap Scan` + `Bitmap Index Scan` on `takes`, and much larger buffer usage | `Execution Time: 9.518 ms` |

## Why the plans differ

1. **Cardinality is different**: `cs6550big` has much more data than `cs6550`, so PostgreSQL chooses a different access path for `takes`.
2. **Operator choice changes**: on the larger dataset, PostgreSQL switches from a simple sequential pass on `takes` to bitmap index/heap access, indicating it expects index-assisted lookup per matching student.
3. **Runtime/IO impact**: buffer hits jump from `80` (`cs6550`) to `3841` (`cs6550big`), and total execution time increases from ~1.4 ms to ~9.5 ms.

## Execution plan images

- `cs6550` plan image: `artifacts/comparison/execution_plan_cs6550.svg`
- `cs6550big` plan image: `artifacts/comparison/execution_plan_cs6550big.svg`

You can open both SVG files in a browser and compare node structure side by side.

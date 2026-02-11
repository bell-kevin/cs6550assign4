# PostgreSQL Query Execution Plan Demo

This demo uses PostgreSQL's native `EXPLAIN` command to capture an execution plan, then renders it to SVG using Graphviz.

## 1) Generate plan JSON in PostgreSQL

```bash
runuser -u postgres -- psql -d cs6550assign4 -At -f scripts/run_explain_plan_json.sql > artifacts/execution_plan.json
```

This is the PostgreSQL command that generates the plan data:

```sql
EXPLAIN (ANALYZE, VERBOSE, BUFFERS, FORMAT JSON)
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

## 2) Render SVG

```bash
python3 scripts/generate_execution_plan_svg.py \
  --input artifacts/execution_plan.json \
  --dot artifacts/execution_plan.dot \
  --svg artifacts/execution_plan.svg
```

## Output Artifacts

- Text plan: `artifacts/execution_plan.txt`
- HTML plan: `artifacts/execution_plan.html`
- JSON plan: `artifacts/execution_plan.json`
- DOT graph: `artifacts/execution_plan.dot`
- SVG diagram: `artifacts/execution_plan.svg`

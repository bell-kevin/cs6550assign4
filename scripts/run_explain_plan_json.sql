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

CREATE OR REPLACE PROCEDURE register_student_for_course(
    p_student_id varchar,
    p_course_id varchar,
    p_section_id varchar,
    p_semester varchar,
    p_year numeric
)
LANGUAGE plpgsql
AS $$
DECLARE
    missing_prereqs text[];
    student_name text;
BEGIN
    SELECT name
    INTO student_name
    FROM student
    WHERE ID = p_student_id;

    SELECT array_agg(c.title ORDER BY c.title)
    INTO missing_prereqs
    FROM prereq pr
    JOIN course c ON c.course_id = pr.prereq_id
    WHERE pr.course_id = p_course_id
      AND NOT EXISTS (
          SELECT 1
          FROM takes t
          WHERE t.ID = p_student_id
            AND t.course_id = pr.prereq_id
            AND t.grade IS NOT NULL
      );

    IF missing_prereqs IS NULL OR array_length(missing_prereqs, 1) IS NULL THEN
        INSERT INTO takes (ID, course_id, sec_id, semester, year, grade)
        VALUES (p_student_id, p_course_id, p_section_id, p_semester, p_year, NULL);
    ELSE
        RAISE NOTICE
            'Student %: please finish prerequisite(s): %',
            student_name,
            array_to_string(missing_prereqs, ', ');
    END IF;
END;
$$;

CALL register_student_for_course('001', 'CS-101', '1', 'Fall', 2024);

CREATE OR REPLACE FUNCTION get_instructor_advisees(p_instructor_id varchar)
RETURNS TABLE(student_id varchar, student_name varchar)
LANGUAGE sql
AS $$
    SELECT s.ID,
           s.name
    FROM advisor a
    JOIN student s ON s.ID = a.s_ID
    WHERE a.i_ID = p_instructor_id
    ORDER BY s.name;
$$;

DO $$
DECLARE
    advisee record;
    has_advisees boolean := false;
    instructor_id varchar := '12345';
BEGIN
    FOR advisee IN
        SELECT *
        FROM get_instructor_advisees(instructor_id)
    LOOP
        has_advisees := true;
        RAISE NOTICE 'Advisee: % (%)', advisee.student_name, advisee.student_id;
    END LOOP;

    IF NOT has_advisees THEN
        RAISE NOTICE 'Instructor % does not advise any students.', instructor_id;
    END IF;
END $$;

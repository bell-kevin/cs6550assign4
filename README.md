<a name="readme-top"></a>

# 

Advanced Database Implementation 1

 Purpose

Apply stored procedure, function, and views. 

Goals

    Implement stored procedures
    
    Implement functions

Requirements

Question 1 (70 points): 

Write a stored procedure as follows. 

The SP takes student_id, course_id, section_id, semester,  and year

It will register the student for the course only if the student has already finished the prerequisite. We can register the student by creating an entry in the takes table. 

If the prerequisites are not met, it will print the student's name and a message asking the student to finish the prerequisite by providing the prerequisite course names. 

Do not worry about recursive prerequisites. 

Submit both the stored procedure and the execution statement to execute the stored procedure. 

Question 2 (30 points):

Provided an instructor ID, and write a function that lists all the students the instructor advises. 

Write an execute statement to execute the function. 

If the instructor does not advise any students, the execute statement is combined with procedural extension statements to print a message mentioning that instructor does not advises any students.

Additional Instructions

Submission

Submit a single file assignment4.sql that contains the stored procedure, function and corresponding execute statements. 


Arpit Christi

    AuthorTeacher

Posted Feb 2 1pm
Discussion Topic: Error in registerStudent stored procedureError in registerStudent stored procedure

The .sql file provided as part of Module 4 contains an error. 

I already changed and updated the file, so the current file should have it fixed. 

If you are planning to use this stored procedure as part of your implementation assignment, please use the fixed stored procedure. 

Here is the statement that will fix it. 

set @limit = (select classroom.capacity from classroom inner join section

 on classroom.building = section.building and classroom.room_number = section.room_number

 where course_id = @s_courseid and sec_id = @s_secid and semester = @s_semester

 and year = @s_year);

<p align="right"><a href="#readme-top">back to top</a></p>

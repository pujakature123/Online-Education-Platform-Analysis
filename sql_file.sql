-- ===============================
-- Online Education LMS Analysis SQL
-- ===============================

-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS lms_analysis;
USE lms_analysis;

-- 2. Create table
CREATE TABLE IF NOT EXISTS student_course (
    student_id VARCHAR(20),
    age INT,
    gender VARCHAR(10),
    country VARCHAR(50),
    device VARCHAR(20),
    course_id VARCHAR(20),
    course_name VARCHAR(255),
    enrollment_date DATE,
    completed BOOLEAN,
    completion_date DATE,
    sessions INT,
    avg_session_minutes INT,
    total_time_minutes INT,
    assignments_assigned INT,
    assignments_submitted INT,
    grade DECIMAL(5,2),
    satisfaction_rating INT,
    last_activity_date DATE
);

-- 3. Enable local infile for CSV import
SET GLOBAL local_infile = 1;

-- 4. Load LMS dataset CSV
LOAD DATA LOCAL INFILE 'C:/Users/vipul/Downloads/online_education_500.csv'
INTO TABLE student_course
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(student_id, age, gender, country, device, course_id, course_name,
 enrollment_date, completed, completion_date, sessions, avg_session_minutes,
 total_time_minutes, assignments_assigned, assignments_submitted, grade,
 satisfaction_rating, last_activity_date);

-- ===============================
-- 5. SQL ANALYSIS TASKS
-- ===============================

-- Task 1: Total enrollments per course
SELECT course_id, course_name, COUNT(*) AS total_enrollments
FROM student_course
GROUP BY course_id, course_name
ORDER BY total_enrollments DESC;

-- Task 2: Completion rate per student
SELECT student_id,
       COUNT(*) AS total_courses,
       SUM(CASE WHEN completed = TRUE THEN 1 ELSE 0 END) AS completed_courses,
       ROUND(SUM(CASE WHEN completed = TRUE THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS completion_rate_percent
FROM student_course
GROUP BY student_id
ORDER BY completion_rate_percent DESC;

-- Task 3: Average time spent per student
SELECT student_id,
       AVG(total_time_minutes) AS avg_time_minutes
FROM student_course
GROUP BY student_id
ORDER BY avg_time_minutes DESC;

-- Task 4: Rank courses by engagement (sessions)
SELECT course_id, course_name,
       SUM(sessions) AS total_sessions
FROM student_course
GROUP BY course_id, course_name
ORDER BY total_sessions DESC;

-- Task 5: Identify dropout students (inactive & not completed)
SELECT student_id, course_id, course_name, completed, last_activity_date
FROM student_course
WHERE completed = FALSE
  AND last_activity_date < DATE_SUB(CURDATE(), INTERVAL 60 DAY);

-- Task 6: Assignments submitted/missed
SELECT student_id, course_id,
       assignments_assigned,
       assignments_submitted,
       (assignments_assigned - assignments_submitted) AS assignments_missed
FROM student_course
ORDER BY assignments_missed DESC;

-- Task 7: Courses with highest satisfaction rating
SELECT course_id, course_name,
       AVG(satisfaction_rating) AS avg_rating
FROM student_course
GROUP BY course_id, course_name
ORDER BY avg_rating DESC;

-- ===============================
-- END OF LMS ANALYSIS SQL
-- ===============================

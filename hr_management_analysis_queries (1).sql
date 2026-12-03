-- =====================================================================================
-- PROJECT: HR Management Analytics (SQL + GenAI Mini Project)
-- DATABASE: HR_Management (MySQL 8.0+)
-- DESCRIPTION: Simplified, clean SQL solutions for Q1-Q10 and Bonus Challenges 1-5
-- =====================================================================================

USE hr_management;


-- Q1. Find the top 10 highest-paid employees with their job title and department.
SELECT first_name, last_name, salary, job_title, department_name, location
FROM employees e
JOIN job_titles jt ON e.job_id = jt.job_id
JOIN departments d ON e.department_id = d.department_id
ORDER BY salary DESC
LIMIT 10;

-- Q2. Show headcount and average salary for each department.
SELECT COUNT(e.employee_id) AS headcount,
       ROUND(AVG(salary), 2) AS 'average salary',
       department_name
FROM employees e JOIN departments d 
ON e.department_id = d.department_id
GROUP BY d.department_name, d.department_id
ORDER BY headcount DESC;

-- Q3. List every employee along with their manager's name (keep the CEO in the result).
select e.first_name AS 'Employee Name', 
       e.last_name AS 'last name', 
       mgr.first_name AS 'Manager name'
from employees e left join employees mgr 
ON e.manager_id = mgr.employee_id;

-- Q4. Find the top 5 managers with the most direct reports.
select mgr.first_name AS manager_name,
       COUNT(e.employee_id) AS total_employees
from employees e join employees mgr
on e.manager_id = mgr.employee_id
group by mgr.employee_id,
         mgr.first_name
order by total_employees desc
limit 5;

-- Q5. Calculate the attrition rate for each department (% of Resigned and Terminated employees).
SELECT department_name,  
	 COUNT(e.employee_id) AS total_employees,
     round(AVG(e.employment_status IN ('Resigned', 'Terminated'))* 100, 2) AS attrition_rate_percentage
FROM departments d natural join employees e 
group by department_name
ORDER BY attrition_rate_percentage DESC;

-- Q6. Find total approved leave days by leave type and department.
SELECT d.department_name,
       l.leave_type,
       SUM(l.total_days) AS total_approved_leave_days
FROM employees e JOIN departments d 
ON e.department_id = d.department_id
JOIN leave_requests l 
ON e.employee_id = l.employee_id
WHERE l.status = 'Approved'
GROUP BY d.department_id, d.department_name, l.leave_type
ORDER BY d.department_name, total_approved_leave_days DESC;

-- Q7. Find active employees who have never applied for any leave.
SELECT e.employee_id,
       CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       d.department_name
FROM employees e
JOIN departments d ON d.department_id = e.department_id
WHERE e.employment_status = 'Active'
  AND NOT EXISTS (SELECT 1 FROM leave_requests lr WHERE lr.employee_id = e.employee_id)
ORDER BY e.employee_id;

-- Q8. Show monthly payroll cost (net pay and bonus) for each department.
SELECT DATE_FORMAT(p.pay_date, '%Y-%m') AS pay_month,
       d.department_name,
       SUM(p.net_pay) AS total_net_pay,
       SUM(p.bonus) AS total_bonus
FROM payroll p
JOIN employees e ON e.employee_id = p.employee_id
JOIN departments d ON d.department_id = e.department_id
GROUP BY pay_month, d.department_name
ORDER BY pay_month, total_net_pay DESC;

-- Q9. Find the average performance rating for each department and year.
SELECT d.department_name,
       pr.review_year,
       COUNT(*) AS reviews,
       ROUND(AVG(pr.rating), 2) AS avg_rating
FROM performance_reviews pr
JOIN employees e ON e.employee_id = pr.employee_id
JOIN departments d ON d.department_id = e.department_id
GROUP BY d.department_name, pr.review_year
ORDER BY pr.review_year, avg_rating DESC;

-- Q10. Find the late-arrival rate per department (check-in after 09:30).
SELECT d.department_name,
       COUNT(a.check_in) AS days_with_checkin,
       SUM(CASE WHEN a.check_in > '09:30:00' THEN 1 ELSE 0 END) AS late_days,
       ROUND(100.0 * SUM(CASE WHEN a.check_in > '09:30:00' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(a.check_in), 0), 2) AS late_rate_pct
FROM attendance a JOIN employees e 
ON e.employee_id = a.employee_id
JOIN departments d 
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY late_rate_pct DESC;


-- =====================================================================================
-- SECTION 12: SIMPLIFIED BONUS CHALLENGES (BONUS 1 - BONUS 5)
-- =====================================================================================

-- BONUS 1. Find employees whose salary is above their department's average salary (Simple Subquery).
SELECT e.employee_id,
       CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       d.department_name,
       e.salary
FROM employees e JOIN departments d 
ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(salary)
    FROM employees 
)
ORDER BY e.salary DESC;

-- BONUS 2. Calculate average tenure in years for each department using hire_date and exit_date.
SELECT d.department_name,
       ROUND(AVG(DATEDIFF(IFNULL(e.exit_date, CURDATE()), e.hire_date) / 365), 2) AS avg_tenure_years
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY avg_tenure_years DESC;


-- BONUS 4. Compare training completion rate with average performance rating for each department.
SELECT d.department_name,
       ROUND(AVG(t.status = 'Completed') * 100, 2) AS training_completion_rate_pct,
       ROUND(AVG(pr.rating), 2) AS avg_performance_rating
FROM departments d JOIN employees e 
ON d.department_id = e.department_id
LEFT JOIN trainings t 
ON e.employee_id = t.employee_id
LEFT JOIN performance_reviews pr 
ON e.employee_id = pr.employee_id
GROUP BY d.department_id, d.department_name
ORDER BY training_completion_rate_pct DESC;

-- BONUS 5. Show monthly net pay with a running total using window functions.
SELECT DATE_FORMAT(pay_date, '%Y-%m') AS pay_month,
       SUM(net_pay) AS monthly_net_pay,
       SUM(SUM(net_pay)) OVER (ORDER BY DATE_FORMAT(pay_date, '%Y-%m')) AS running_total_net_pay
FROM payroll
GROUP BY pay_month
ORDER BY pay_month;

-- ==========================================================================================================================================
--                                                             END
-- ==========================================================================================================================================

use hr_management;



-- * 100, 2




SELECT department_name,  
	 COUNT(e.employee_id) AS total_employees,
     round(AVG(e.employment_status IN ('Resigned', 'Terminated'))* 100, 2) AS attrition_rate_percentage
FROM departments d natural join employees e 
group by department_name
ORDER BY attrition_rate_percentage DESC;



select * from employees;


-- ROUND(100.0 * SUM(CASE WHEN a.check_in > '09:30:00' THEN 1 ELSE 0 END)/


SELECT d.department_name,
       COUNT(a.check_in) AS days_with_checkin,
       SUM(CASE WHEN a.check_in > '09:30:00' THEN 1 ELSE 0 END) AS late_days,
       round(100.0 * SUM(CASE WHEN a.check_in > '09:30:00' THEN 1 ELSE 0 END)/nullif (COUNT(a.check_in),0),2) AS late_rate_pct
FROM attendance a JOIN employees e 
ON e.employee_id = a.employee_id
JOIN departments d 
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
order by late_rate_pct desc;


select * from attendance;
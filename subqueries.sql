-- ============================================================
-- Day 25: MySQL Subqueries - Setup & Examples
-- ============================================================

CREATE DATABASE IF NOT EXISTS day25_subqueries;
USE day25_subqueries;

-- ------------------------------------------------------------
-- 1. Sample Schema & Data
-- ------------------------------------------------------------

DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT,
    salary DECIMAL(10, 2) NOT NULL,
    hire_date DATE NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(80) NOT NULL,
    dept_id INT,
    budget DECIMAL(12, 2) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments (dept_id, dept_name, location) VALUES
(1, 'Engineering', 'Bengaluru'),
(2, 'Marketing', 'Mumbai'),
(3, 'HR', 'Delhi'),
(4, 'Finance', 'Mumbai');

INSERT INTO employees (emp_id, emp_name, dept_id, salary, hire_date) VALUES
(101, 'Aarav', 1, 95000.00, '2022-03-15'),
(102, 'Diya', 1, 110000.00, '2021-07-01'),
(103, 'Rohan', 2, 65000.00, '2023-01-10'),
(104, 'Meera', 2, 72000.00, '2022-11-20'),
(105, 'Kabir', 3, 55000.00, '2024-02-05'),
(106, 'Ananya', 4, 88000.00, '2021-09-12'),
(107, 'Vikram', 1, 82000.00, '2023-06-18');

INSERT INTO projects (project_id, project_name, dept_id, budget) VALUES
(201, 'Cloud Migration', 1, 500000.00),
(202, 'Brand Refresh', 2, 150000.00),
(203, 'AI Chatbot', 1, 350000.00),
(204, 'Audit Automation', 4, 200000.00);

-- ------------------------------------------------------------
-- 2. Scalar Subquery (Single Value)
-- ------------------------------------------------------------

-- Find employees earning more than the average salary
SELECT emp_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Show each employee's salary alongside the company average
SELECT
    emp_name,
    salary,
    (SELECT ROUND(AVG(salary), 2) FROM employees) AS avg_company_salary
FROM employees;

-- ------------------------------------------------------------
-- 3. Single-Row Subquery
-- ------------------------------------------------------------

-- Find employees who work in the same department as 'Aarav'
SELECT emp_name, dept_id
FROM employees
WHERE dept_id = (
    SELECT dept_id
    FROM employees
    WHERE emp_name = 'Aarav'
)
AND emp_name <> 'Aarav';

-- ------------------------------------------------------------
-- 4. Multi-Row Subquery (IN, NOT IN, ANY, ALL)
-- ------------------------------------------------------------

-- IN: Employees working in departments located in 'Mumbai'
SELECT emp_name, salary
FROM employees
WHERE dept_id IN (
    SELECT dept_id
    FROM departments
    WHERE location = 'Mumbai'
);

-- ANY: Employees earning more than ANY employee in Marketing (dept_id = 2)
SELECT emp_name, salary
FROM employees
WHERE salary > ANY (
    SELECT salary
    FROM employees
    WHERE dept_id = 2
);

-- ALL: Employees earning more than ALL employees in Marketing (dept_id = 2)
SELECT emp_name, salary
FROM employees
WHERE salary > ALL (
    SELECT salary
    FROM employees
    WHERE dept_id = 2
);

-- ------------------------------------------------------------
-- 5. Multi-Column Subquery
-- ------------------------------------------------------------

-- Find employees who earn the highest salary in their respective department
SELECT emp_name, dept_id, salary
FROM employees
WHERE (dept_id, salary) IN (
    SELECT dept_id, MAX(salary)
    FROM employees
    GROUP BY dept_id
);

-- ------------------------------------------------------------
-- 6. Correlated Subquery
-- ------------------------------------------------------------

-- Find employees earning more than the average salary of their own department
SELECT e1.emp_name, e1.dept_id, e1.salary
FROM employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.dept_id = e1.dept_id
);

-- ------------------------------------------------------------
-- 7. EXISTS and NOT EXISTS
-- ------------------------------------------------------------

-- EXISTS: Departments that have at least one active project
SELECT dept_name, location
FROM departments d
WHERE EXISTS (
    SELECT 1
    FROM projects p
    WHERE p.dept_id = d.dept_id
);

-- NOT EXISTS: Departments that do NOT have any active projects
SELECT dept_name, location
FROM departments d
WHERE NOT EXISTS (
    SELECT 1
    FROM projects p
    WHERE p.dept_id = d.dept_id
);

-- ------------------------------------------------------------
-- 8. Derived Table (Subquery in FROM)
-- ------------------------------------------------------------

-- Average salary per department, filtered to departments with avg > 75000
SELECT dept_summary.dept_id, dept_summary.avg_sal
FROM (
    SELECT dept_id, ROUND(AVG(salary), 2) AS avg_sal
    FROM employees
    GROUP BY dept_id
) AS dept_summary
WHERE dept_summary.avg_sal > 75000;

-- ------------------------------------------------------------
-- 9. Subquery in HAVING
-- ------------------------------------------------------------

-- Departments whose average salary is greater than the overall company average
SELECT dept_id, ROUND(AVG(salary), 2) AS dept_avg
FROM employees
GROUP BY dept_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees);

-- ------------------------------------------------------------
-- 10. Subqueries in DML (UPDATE / DELETE)
-- ------------------------------------------------------------

-- Give a 10% raise to employees in departments with a project budget > 300000
UPDATE employees
SET salary = salary * 1.10
WHERE dept_id IN (
    SELECT dept_id
    FROM projects
    WHERE budget > 300000
);

-- Verify updated salaries
SELECT emp_name, dept_id, salary FROM employees;

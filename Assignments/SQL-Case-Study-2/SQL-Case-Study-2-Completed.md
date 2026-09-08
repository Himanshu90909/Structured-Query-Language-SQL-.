# SQL Case Study – 2

**SQL Dialect: MySQL 8.0+**  
**Author: Himanshu Suthar**

## 1. Create Tables and Insert Data

```sql
CREATE TABLE Location (
    Location_ID INT PRIMARY KEY,
    City VARCHAR(50) NOT NULL
);

CREATE TABLE Department (
    Department_Id INT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Location_Id INT,
    CONSTRAINT fk_department_location
        FOREIGN KEY (Location_Id) REFERENCES Location(Location_ID)
);

CREATE TABLE Job (
    Job_ID INT PRIMARY KEY,
    Designation VARCHAR(50) NOT NULL
);

CREATE TABLE Employee (
    Employee_Id INT PRIMARY KEY,
    Last_Name VARCHAR(50) NOT NULL,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name CHAR(1),
    Job_Id INT,
    Hire_Date DATE,
    Salary DECIMAL(10,2),
    Comm DECIMAL(10,2),
    Department_Id INT,
    CONSTRAINT fk_employee_job
        FOREIGN KEY (Job_Id) REFERENCES Job(Job_ID),
    CONSTRAINT fk_employee_department
        FOREIGN KEY (Department_Id) REFERENCES Department(Department_Id)
);
```

```sql
INSERT INTO Location (Location_ID, City) VALUES
(122, 'New York'),
(123, 'Dallas'),
(124, 'Chicago'),
(167, 'Boston');

INSERT INTO Department (Department_Id, Name, Location_Id) VALUES
(10, 'Accounting', 122),
(20, 'Sales', 124),
(30, 'Research', 123),
(40, 'Operations', 167);

INSERT INTO Job (Job_ID, Designation) VALUES
(667, 'Clerk'),
(668, 'Staff'),
(669, 'Analyst'),
(670, 'Sales Person'),
(671, 'Manager'),
(672, 'President');

INSERT INTO Employee
(Employee_Id, Last_Name, First_Name, Middle_Name, Job_Id, Hire_Date, Salary, Comm, Department_Id)
VALUES
(7369, 'Smith',  'John',    'Q', 667, '1984-12-17',  800, NULL, 20),
(7499, 'Allen',  'Kevin',   'J', 670, '1985-02-20', 1600,  300, 30),
(755,  'Doyle',  'Jean',    'K', 671, '1985-04-04', 2850, NULL, 30),
(756,  'Dennis', 'Lynn',    'S', 671, '1985-05-15', 2750, NULL, 30),
(757,  'Baker',  'Leslie',  'D', 671, '1985-06-10', 2200, NULL, 40),
(7521, 'Wark',   'Cynthia', 'D', 670, '1985-02-22', 1250,  50,  30);
```

## 2. Simple Queries

### 1. List all employee details

```sql
SELECT * FROM Employee;
```

### 2. List all department details

```sql
SELECT * FROM Department;
```

### 3. List all job details

```sql
SELECT * FROM Job;
```

### 4. List all locations

```sql
SELECT * FROM Location;
```

### 5. Display first name, last name, salary, and commission

```sql
SELECT First_Name, Last_Name, Salary, Comm
FROM Employee;
```

### 6. Display employee ID, last name, and department ID with aliases

```sql
SELECT
    Employee_Id AS `ID of the Employee`,
    Last_Name AS `Name of the Employee`,
    Department_Id AS Dep_id
FROM Employee;
```

### 7. Display annual salary with employee names

```sql
SELECT
    First_Name,
    Last_Name,
    Salary * 12 AS annual_salary
FROM Employee;
```

## 3. WHERE Condition

### 1. Display the details of Smith

```sql
SELECT *
FROM Employee
WHERE Last_Name = 'Smith';
```

### 2. Employees working in department 20

```sql
SELECT *
FROM Employee
WHERE Department_Id = 20;
```

### 3. Employees earning between 2000 and 3000

```sql
SELECT *
FROM Employee
WHERE Salary BETWEEN 2000 AND 3000;
```

### 4. Employees working in department 10 or 20

```sql
SELECT *
FROM Employee
WHERE Department_Id IN (10, 20);
```

### 5. Employees not working in department 10 or 30

```sql
SELECT *
FROM Employee
WHERE Department_Id NOT IN (10, 30);
```

### 6. Employees whose name starts with L

```sql
SELECT *
FROM Employee
WHERE First_Name LIKE 'L%';
```

### 7. Employees whose name starts with L and ends with E

```sql
SELECT *
FROM Employee
WHERE UPPER(First_Name) LIKE 'L%E';
```

### 8. Employees whose name has four characters and starts with J

```sql
SELECT *
FROM Employee
WHERE First_Name LIKE 'J___';
```

### 9. Department 30 employees earning more than 2500

```sql
SELECT *
FROM Employee
WHERE Department_Id = 30
  AND Salary > 2500;
```

### 10. Employees not receiving commission

```sql
SELECT *
FROM Employee
WHERE Comm IS NULL;
```

## 4. ORDER BY Clause

### 1. Employee ID and last name in ascending employee-ID order

```sql
SELECT Employee_Id, Last_Name
FROM Employee
ORDER BY Employee_Id ASC;
```

### 2. Employee ID and name in descending salary order

```sql
SELECT Employee_Id, First_Name, Last_Name
FROM Employee
ORDER BY Salary DESC;
```

### 3. Employees in ascending last-name order

```sql
SELECT *
FROM Employee
ORDER BY Last_Name ASC;
```

### 4. Last name ascending and department ID descending

```sql
SELECT *
FROM Employee
ORDER BY Last_Name ASC, Department_Id DESC;
```

## 5. GROUP BY and HAVING Clause

### 1. Department-wise maximum, minimum, and average salary

```sql
SELECT
    Department_Id,
    MAX(Salary) AS maximum_salary,
    MIN(Salary) AS minimum_salary,
    AVG(Salary) AS average_salary
FROM Employee
GROUP BY Department_Id;
```

### 2. Job-wise maximum, minimum, and average salary

```sql
SELECT
    Job_Id,
    MAX(Salary) AS maximum_salary,
    MIN(Salary) AS minimum_salary,
    AVG(Salary) AS average_salary
FROM Employee
GROUP BY Job_Id;
```

### 3. Number of employees who joined each month in ascending order

```sql
SELECT
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
GROUP BY MONTH(Hire_Date)
ORDER BY joining_month ASC;
```

### 4. Number of employees for each month and year

```sql
SELECT
    YEAR(Hire_Date) AS joining_year,
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
GROUP BY YEAR(Hire_Date), MONTH(Hire_Date)
ORDER BY joining_year ASC, joining_month ASC;
```

### 5. Department IDs having at least four employees

```sql
SELECT Department_Id, COUNT(*) AS employee_count
FROM Employee
GROUP BY Department_Id
HAVING COUNT(*) >= 4;
```

### 6. Number of employees who joined in February

```sql
SELECT COUNT(*) AS employees_joined_in_february
FROM Employee
WHERE MONTH(Hire_Date) = 2;
```

### 7. Number of employees who joined in January

```sql
SELECT COUNT(*) AS employees_joined_in_january
FROM Employee
WHERE MONTH(Hire_Date) = 1;
```

### 8. Number of employees who joined in 1985

```sql
SELECT COUNT(*) AS employees_joined_in_1985
FROM Employee
WHERE YEAR(Hire_Date) = 1985;
```

### 9. Number of employees who joined each month in 1985

```sql
SELECT
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
WHERE YEAR(Hire_Date) = 1985
GROUP BY MONTH(Hire_Date)
ORDER BY joining_month ASC;
```

### 10. Number of employees who joined in April 1985

```sql
SELECT COUNT(*) AS employees_joined_in_april_1985
FROM Employee
WHERE Hire_Date >= '1985-04-01'
  AND Hire_Date < '1985-05-01';
```

### 11. Department IDs having at least three employees joining in April 1985

```sql
SELECT Department_Id, COUNT(*) AS employee_count
FROM Employee
WHERE Hire_Date >= '1985-04-01'
  AND Hire_Date < '1985-05-01'
GROUP BY Department_Id
HAVING COUNT(*) >= 3;
```

## 6. Joins

### 1. Employees with department names

```sql
SELECT
    e.Employee_Id,
    e.First_Name,
    e.Last_Name,
    d.Name AS department_name
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id;
```

### 2. Employees with their designations

```sql
SELECT
    e.Employee_Id,
    e.First_Name,
    e.Last_Name,
    j.Designation
FROM Employee AS e
JOIN Job AS j
  ON j.Job_ID = e.Job_Id;
```

### 3. Employees with department names and city

```sql
SELECT
    e.Employee_Id,
    e.First_Name,
    e.Last_Name,
    d.Name AS department_name,
    l.City
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
JOIN Location AS l
  ON l.Location_ID = d.Location_Id;
```

### 4. Number of employees in each department with department names

```sql
SELECT
    d.Department_Id,
    d.Name AS department_name,
    COUNT(e.Employee_Id) AS employee_count
FROM Department AS d
LEFT JOIN Employee AS e
  ON e.Department_Id = d.Department_Id
GROUP BY d.Department_Id, d.Name
ORDER BY d.Department_Id;
```

### 5. Number of employees working in the Sales department

```sql
SELECT COUNT(*) AS sales_employee_count
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
WHERE d.Name = 'Sales';
```

### 6. Departments having at least three employees, names in ascending order

```sql
SELECT
    d.Name AS department_name,
    COUNT(e.Employee_Id) AS employee_count
FROM Department AS d
JOIN Employee AS e
  ON e.Department_Id = d.Department_Id
GROUP BY d.Department_Id, d.Name
HAVING COUNT(e.Employee_Id) >= 3
ORDER BY department_name ASC;
```

### 7. Number of employees working in Dallas

```sql
SELECT COUNT(*) AS dallas_employee_count
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
JOIN Location AS l
  ON l.Location_ID = d.Location_Id
WHERE l.City = 'Dallas';
```

### 8. All employees in Sales or Operations departments

```sql
SELECT
    e.*,
    d.Name AS department_name
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
WHERE d.Name IN ('Sales', 'Operations');
```

## 7. Conditional Statement

The following salary-grade bands are used: **Grade A:** salary 3000 or more; **Grade B:** 2000–2999.99; **Grade C:** 1000–1999.99; **Grade D:** below 1000.

### 1. Employee details with salary grades

```sql
SELECT
    e.*,
    CASE
        WHEN Salary >= 3000 THEN 'A'
        WHEN Salary >= 2000 THEN 'B'
        WHEN Salary >= 1000 THEN 'C'
        ELSE 'D'
    END AS salary_grade
FROM Employee AS e;
```

### 2. Number of employees grade-wise

```sql
SELECT
    salary_grade,
    COUNT(*) AS employee_count
FROM (
    SELECT
        CASE
            WHEN Salary >= 3000 THEN 'A'
            WHEN Salary >= 2000 THEN 'B'
            WHEN Salary >= 1000 THEN 'C'
            ELSE 'D'
        END AS salary_grade
    FROM Employee
) AS graded_employees
GROUP BY salary_grade
ORDER BY salary_grade;
```

### 3. Salary grades and employee count for salaries between 2000 and 5000

```sql
SELECT
    CASE
        WHEN Salary >= 3000 THEN 'A'
        WHEN Salary >= 2000 THEN 'B'
        ELSE 'Below B'
    END AS salary_grade,
    COUNT(*) AS employee_count
FROM Employee
WHERE Salary BETWEEN 2000 AND 5000
GROUP BY salary_grade
ORDER BY salary_grade;
```

## 8. Subqueries

### 1. Employees who receive the maximum salary

```sql
SELECT *
FROM Employee
WHERE Salary = (SELECT MAX(Salary) FROM Employee);
```

### 2. Employees working in the Sales department

```sql
SELECT *
FROM Employee
WHERE Department_Id = (
    SELECT Department_Id
    FROM Department
    WHERE Name = 'Sales'
);
```

### 3. Employees working as Clerks

```sql
SELECT *
FROM Employee
WHERE Job_Id = (
    SELECT Job_ID
    FROM Job
    WHERE Designation = 'Clerk'
);
```

### 4. Employees living in Boston

```sql
SELECT e.*
FROM Employee AS e
WHERE e.Department_Id IN (
    SELECT d.Department_Id
    FROM Department AS d
    WHERE d.Location_Id = (
        SELECT Location_ID
        FROM Location
        WHERE City = 'Boston'
    )
);
```

### 5. Number of employees working in Sales

```sql
SELECT COUNT(*) AS sales_employee_count
FROM Employee
WHERE Department_Id = (
    SELECT Department_Id
    FROM Department
    WHERE Name = 'Sales'
);
```

### 6. Increase salaries of Clerks by 10%

```sql
UPDATE Employee
SET Salary = Salary * 1.10
WHERE Job_Id = (
    SELECT Job_ID
    FROM Job
    WHERE Designation = 'Clerk'
);
```

### 7. Employee details for the second-highest salary

```sql
SELECT *
FROM Employee
WHERE Salary = (
    SELECT MAX(Salary)
    FROM Employee
    WHERE Salary < (SELECT MAX(Salary) FROM Employee)
);
```

### 8. Employees earning more than every employee in department 30

```sql
SELECT *
FROM Employee
WHERE Salary > ALL (
    SELECT Salary
    FROM Employee
    WHERE Department_Id = 30
);
```

### 9. Department having no employees

```sql
SELECT d.*
FROM Department AS d
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee AS e
    WHERE e.Department_Id = d.Department_Id
);
```

### 10. Employees earning more than the average salary of their department

```sql
SELECT e.*
FROM Employee AS e
WHERE e.Salary > (
    SELECT AVG(e2.Salary)
    FROM Employee AS e2
    WHERE e2.Department_Id = e.Department_Id
);
```

**End of Assignment**

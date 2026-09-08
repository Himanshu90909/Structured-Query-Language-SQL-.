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

SELECT * FROM Employee;

SELECT * FROM Department;

SELECT * FROM Job;

SELECT * FROM Location;

SELECT First_Name, Last_Name, Salary, Comm
FROM Employee;

SELECT
    Employee_Id AS `ID of the Employee`,
    Last_Name AS `Name of the Employee`,
    Department_Id AS Dep_id
FROM Employee;

SELECT
    First_Name,
    Last_Name,
    Salary * 12 AS annual_salary
FROM Employee;

SELECT *
FROM Employee
WHERE Last_Name = 'Smith';

SELECT *
FROM Employee
WHERE Department_Id = 20;

SELECT *
FROM Employee
WHERE Salary BETWEEN 2000 AND 3000;

SELECT *
FROM Employee
WHERE Department_Id IN (10, 20);

SELECT *
FROM Employee
WHERE Department_Id NOT IN (10, 30);

SELECT *
FROM Employee
WHERE First_Name LIKE 'L%';

SELECT *
FROM Employee
WHERE UPPER(First_Name) LIKE 'L%E';

SELECT *
FROM Employee
WHERE First_Name LIKE 'J___';

SELECT *
FROM Employee
WHERE Department_Id = 30
  AND Salary > 2500;

SELECT *
FROM Employee
WHERE Comm IS NULL;

SELECT Employee_Id, Last_Name
FROM Employee
ORDER BY Employee_Id ASC;

SELECT Employee_Id, First_Name, Last_Name
FROM Employee
ORDER BY Salary DESC;

SELECT *
FROM Employee
ORDER BY Last_Name ASC;

SELECT *
FROM Employee
ORDER BY Last_Name ASC, Department_Id DESC;

SELECT
    Department_Id,
    MAX(Salary) AS maximum_salary,
    MIN(Salary) AS minimum_salary,
    AVG(Salary) AS average_salary
FROM Employee
GROUP BY Department_Id;

SELECT
    Job_Id,
    MAX(Salary) AS maximum_salary,
    MIN(Salary) AS minimum_salary,
    AVG(Salary) AS average_salary
FROM Employee
GROUP BY Job_Id;

SELECT
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
GROUP BY MONTH(Hire_Date)
ORDER BY joining_month ASC;

SELECT
    YEAR(Hire_Date) AS joining_year,
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
GROUP BY YEAR(Hire_Date), MONTH(Hire_Date)
ORDER BY joining_year ASC, joining_month ASC;

SELECT Department_Id, COUNT(*) AS employee_count
FROM Employee
GROUP BY Department_Id
HAVING COUNT(*) >= 4;

SELECT COUNT(*) AS employees_joined_in_february
FROM Employee
WHERE MONTH(Hire_Date) = 2;

SELECT COUNT(*) AS employees_joined_in_january
FROM Employee
WHERE MONTH(Hire_Date) = 1;

SELECT COUNT(*) AS employees_joined_in_1985
FROM Employee
WHERE YEAR(Hire_Date) = 1985;

SELECT
    MONTH(Hire_Date) AS joining_month,
    COUNT(*) AS employee_count
FROM Employee
WHERE YEAR(Hire_Date) = 1985
GROUP BY MONTH(Hire_Date)
ORDER BY joining_month ASC;

SELECT COUNT(*) AS employees_joined_in_april_1985
FROM Employee
WHERE Hire_Date >= '1985-04-01'
  AND Hire_Date < '1985-05-01';

SELECT Department_Id, COUNT(*) AS employee_count
FROM Employee
WHERE Hire_Date >= '1985-04-01'
  AND Hire_Date < '1985-05-01'
GROUP BY Department_Id
HAVING COUNT(*) >= 3;

SELECT
    e.Employee_Id,
    e.First_Name,
    e.Last_Name,
    d.Name AS department_name
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id;

SELECT
    e.Employee_Id,
    e.First_Name,
    e.Last_Name,
    j.Designation
FROM Employee AS e
JOIN Job AS j
  ON j.Job_ID = e.Job_Id;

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

SELECT
    d.Department_Id,
    d.Name AS department_name,
    COUNT(e.Employee_Id) AS employee_count
FROM Department AS d
LEFT JOIN Employee AS e
  ON e.Department_Id = d.Department_Id
GROUP BY d.Department_Id, d.Name
ORDER BY d.Department_Id;

SELECT COUNT(*) AS sales_employee_count
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
WHERE d.Name = 'Sales';

SELECT
    d.Name AS department_name,
    COUNT(e.Employee_Id) AS employee_count
FROM Department AS d
JOIN Employee AS e
  ON e.Department_Id = d.Department_Id
GROUP BY d.Department_Id, d.Name
HAVING COUNT(e.Employee_Id) >= 3
ORDER BY department_name ASC;

SELECT COUNT(*) AS dallas_employee_count
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
JOIN Location AS l
  ON l.Location_ID = d.Location_Id
WHERE l.City = 'Dallas';

SELECT
    e.*,
    d.Name AS department_name
FROM Employee AS e
JOIN Department AS d
  ON d.Department_Id = e.Department_Id
WHERE d.Name IN ('Sales', 'Operations');

SELECT
    e.*,
    CASE
        WHEN Salary >= 3000 THEN 'A'
        WHEN Salary >= 2000 THEN 'B'
        WHEN Salary >= 1000 THEN 'C'
        ELSE 'D'
    END AS salary_grade
FROM Employee AS e;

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

SELECT *
FROM Employee
WHERE Salary = (SELECT MAX(Salary) FROM Employee);

SELECT *
FROM Employee
WHERE Department_Id = (
    SELECT Department_Id
    FROM Department
    WHERE Name = 'Sales'
);

SELECT *
FROM Employee
WHERE Job_Id = (
    SELECT Job_ID
    FROM Job
    WHERE Designation = 'Clerk'
);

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

SELECT COUNT(*) AS sales_employee_count
FROM Employee
WHERE Department_Id = (
    SELECT Department_Id
    FROM Department
    WHERE Name = 'Sales'
);

UPDATE Employee
SET Salary = Salary * 1.10
WHERE Job_Id = (
    SELECT Job_ID
    FROM Job
    WHERE Designation = 'Clerk'
);

SELECT *
FROM Employee
WHERE Salary = (
    SELECT MAX(Salary)
    FROM Employee
    WHERE Salary < (SELECT MAX(Salary) FROM Employee)
);

SELECT *
FROM Employee
WHERE Salary > ALL (
    SELECT Salary
    FROM Employee
    WHERE Department_Id = 30
);

SELECT d.*
FROM Department AS d
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee AS e
    WHERE e.Department_Id = d.Department_Id
);

SELECT e.*
FROM Employee AS e
WHERE e.Salary > (
    SELECT AVG(e2.Salary)
    FROM Employee AS e2
    WHERE e2.Department_Id = e.Department_Id
);

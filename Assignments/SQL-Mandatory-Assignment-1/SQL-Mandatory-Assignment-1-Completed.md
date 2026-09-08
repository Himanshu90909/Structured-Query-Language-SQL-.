# SQL Mandatory Assignment 1

**Database:** ABC Fashion Sales Order Processing System  
**SQL Dialect:** MySQL 8.0+  
**Author:** Himanshu Suthar

## Dataset and Table Creation

### Salesman Table

```sql
CREATE TABLE Salesman (
    SalesmanId INT,
    SalesmanName VARCHAR(50) NOT NULL,
    Commission DECIMAL(10,2),
    City VARCHAR(50),
    Age INT
);
```

### Customer Table

```sql
CREATE TABLE Customer (
    SalesmanId INT,
    CustomerId INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    PurchaseAmount DECIMAL(10,2)
);
```

### Orders Table

```sql
CREATE TABLE Orders (
    OrderId INT PRIMARY KEY,
    CustomerId INT,
    SalesmanId INT,
    OrderDate DATE,
    Amount DECIMAL(10,2)
);
```

## Insert the Given Records

```sql
INSERT INTO Salesman
(SalesmanId, SalesmanName, Commission, City, Age)
VALUES
(101, 'Joe',   50,  'California', 17),
(102, 'Simon', 75,  'Texas',      25),
(103, 'Jessie',105, 'Florida',    35),
(104, 'Danny', 100, 'Texas',      22),
(105, 'Lia',   65,  'New Jersey', 30);

INSERT INTO Customer
(SalesmanId, CustomerId, CustomerName, PurchaseAmount)
VALUES
(101, 2345, 'Andrew', 550),
(103, 1575, 'Lucky',  4500),
(104, 2345, 'Andrew', 4000),
(107, 3747, 'Remona', 2700),
(110, 4004, 'Julia',  4545);

INSERT INTO Orders
(OrderId, CustomerId, SalesmanId, OrderDate, Amount)
VALUES
(5001, 2345, 101, '2021-07-04',  550),
(5003, 1234, 105, '2022-02-15', 1500);
```

## Tasks and Solutions

### 1. Insert a new record in the `Orders` table

```sql
INSERT INTO Orders
(OrderId, CustomerId, SalesmanId, OrderDate, Amount)
VALUES
(5004, 4004, 103, '2022-03-10', 4545);
```

### 2. Add the requested constraints

#### Add a primary key on `SalesmanId` in `Salesman`

```sql
ALTER TABLE Salesman
ADD CONSTRAINT pk_salesman PRIMARY KEY (SalesmanId);
```

#### Add a default value for `City` in `Salesman`

```sql
ALTER TABLE Salesman
ALTER COLUMN City SET DEFAULT 'Unknown';
```

#### Add a foreign key on `SalesmanId` in `Customer`

```sql
ALTER TABLE Customer
ADD CONSTRAINT fk_customer_salesman
FOREIGN KEY (SalesmanId) REFERENCES Salesman(SalesmanId);
```

#### Add a NOT NULL constraint to `CustomerName`

```sql
ALTER TABLE Customer
MODIFY CustomerName VARCHAR(50) NOT NULL;
```

> **Execution note:** The sample data contains customer rows with `SalesmanId` values 107 and 110, while the supplied Salesman table contains IDs 101–105. MySQL will reject the foreign-key alteration until those orphan rows are corrected or removed. To preserve the supplied sample data while enforcing the relationship, use this cleanup before the `ALTER TABLE` statement:

```sql
DELETE FROM Customer
WHERE SalesmanId NOT IN (
    SELECT SalesmanId FROM Salesman
);
```

### 3. Customers whose name ends with `N` and purchase amount is greater than 500

```sql
SELECT
    CustomerId,
    CustomerName,
    PurchaseAmount
FROM Customer
WHERE UPPER(CustomerName) LIKE '%N'
  AND PurchaseAmount > 500;
```

### 4. Set operators for unique and duplicate `SalesmanId` values

#### Unique values using `UNION`

`UNION` removes duplicate values.

```sql
SELECT SalesmanId
FROM Salesman
UNION
SELECT SalesmanId
FROM Orders;
```

#### Values including duplicates using `UNION ALL`

`UNION ALL` retains duplicate values from both result sets.

```sql
SELECT SalesmanId
FROM Salesman
UNION ALL
SELECT SalesmanId
FROM Orders;
```

### 5. Matching records with purchase amount between 500 and 1500

The required output columns are Order Date, Salesman Name, Customer Name, Commission, and City. The matching records are joined through `SalesmanId` and `CustomerId`.

```sql
SELECT
    o.OrderDate AS order_date,
    s.SalesmanName AS salesman_name,
    c.CustomerName AS customer_name,
    s.Commission AS commission,
    s.City AS city
FROM Orders AS o
JOIN Salesman AS s
  ON s.SalesmanId = o.SalesmanId
JOIN Customer AS c
  ON c.CustomerId = o.CustomerId
WHERE c.PurchaseAmount BETWEEN 500 AND 1500;
```

### 6. Fetch all results from `Salesman` and `Orders` using a RIGHT JOIN

A right join preserves every row from the right-side table, which is `Orders` in this query.

```sql
SELECT
    s.SalesmanId,
    s.SalesmanName,
    s.Commission,
    s.City,
    s.Age,
    o.OrderId,
    o.CustomerId,
    o.OrderDate,
    o.Amount
FROM Salesman AS s
RIGHT JOIN Orders AS o
  ON s.SalesmanId = o.SalesmanId;
```

**End of Assignment**

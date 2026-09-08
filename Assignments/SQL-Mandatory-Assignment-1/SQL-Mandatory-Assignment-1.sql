CREATE TABLE Salesman (
    SalesmanId INT,
    SalesmanName VARCHAR(50) NOT NULL,
    Commission DECIMAL(10,2),
    City VARCHAR(50),
    Age INT
);

CREATE TABLE Customer (
    SalesmanId INT,
    CustomerId INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    PurchaseAmount DECIMAL(10,2)
);

CREATE TABLE Orders (
    OrderId INT PRIMARY KEY,
    CustomerId INT,
    SalesmanId INT,
    OrderDate DATE,
    Amount DECIMAL(10,2)
);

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

INSERT INTO Orders
(OrderId, CustomerId, SalesmanId, OrderDate, Amount)
VALUES
(5004, 4004, 103, '2022-03-10', 4545);

ALTER TABLE Salesman
ADD CONSTRAINT pk_salesman PRIMARY KEY (SalesmanId);

ALTER TABLE Salesman
ALTER COLUMN City SET DEFAULT 'Unknown';

ALTER TABLE Customer
ADD CONSTRAINT fk_customer_salesman
FOREIGN KEY (SalesmanId) REFERENCES Salesman(SalesmanId);

ALTER TABLE Customer
MODIFY CustomerName VARCHAR(50) NOT NULL;

DELETE FROM Customer
WHERE SalesmanId NOT IN (
    SELECT SalesmanId FROM Salesman
);

SELECT
    CustomerId,
    CustomerName,
    PurchaseAmount
FROM Customer
WHERE UPPER(CustomerName) LIKE '%N'
  AND PurchaseAmount > 500;

SELECT SalesmanId
FROM Salesman
UNION
SELECT SalesmanId
FROM Orders;

SELECT SalesmanId
FROM Salesman
UNION ALL
SELECT SalesmanId
FROM Orders;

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

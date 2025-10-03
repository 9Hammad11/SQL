--Scenario 1: HR wants a list of all employees who are salaried employees (not hourly).

SELECT BusinessEntityID, JobTitle, SalariedFlag 
FROM HumanResources.Employee
WHERE SalariedFlag = 1

--Scenario 2: A marketing team wants a list of products that cost more than $500.

SELECT ProductID, Name, ListPrice
From Production.Product 
WHERE ListPrice > 500

--Scenario 3: Logistics team needs a list of orders placed after 1st January 2022.

SELECT SalesOrderID, OrderDate, TotalDue
FROM Sales.SalesOrderHeader
WHERE OrderDate > '2022-01-01'

--Scenario 4: HR wants to find salaried employees who are also male.

SELECT BusinessEntityID, Gender, SalariedFlag
FROM HumanResources.Employee 
WHERE Gender = 'M' AND SalariedFlag = 1

--Scenario 5: A product manager wants to find products that are either Red or Black.

SELECT ProductID, Name, Color
FROM Production.Product 
WHERE Color = 'Red' or Color = 'Black'

--The sales team needs all stores whose name starts with 'A' for a special discount

SELECT BusinessEntityID, Name
FROM Sales.Store 
WHERE Name LIKE 'A%'
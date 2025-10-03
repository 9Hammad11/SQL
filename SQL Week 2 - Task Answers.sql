Use AdventureWorks2019

--1. Customer Contact List
--Scenario: A sales representative needs a list of all customers along with their full name, email address, and phone number for a call campaign.

Select CONCAT(FirstName,' ',MiddleName,' ',LastName) AS Full_Name, EmailAddress, PhoneNumber 
From Person.Person AS per
RIGHT JOIN Person.EmailAddress AS em 
ON per.BusinessEntityID = em.BusinessEntityID
RIGHT JOIN Person.PersonPhone pph
ON per.BusinessEntityID = pph.BusinessEntityID

--2. Top 10 Expensive Products
--Scenario: The product management team is reviewing high-cost items. Retrieve the top 10 products with the highest list prices.

Select TOP 10 * From Production.Product
Order By ListPrice DESC

--3. Total Sales by Territory
--Scenario: A regional director wants to see the total sales amount per territory.

Select sto.Name AS Territory_Name, SUM(SubTotal) AS Total_Sales_Amount_Per_Territory 
From Sales.SalesOrderHeader AS soh
LEFT JOIN Sales.SalesTerritory AS sto
ON soh.TerritoryID = sto.TerritoryID
GROUP BY sto.Name
ORDER BY sto.Name

--4. Employees and Their Managers
--Scenario: HR is building an internal directory and wants a list of employees alongside their immediate manager's name.

--5. Monthly Sales Trend for 2014
--Scenario: A business analyst needs a monthly breakdown of sales revenue for the year 2014 to identify seasonal trends.

SELECT YEAR(soh.OrderDate) AS 'Year' , MONTH(soh.OrderDate) AS 'Month', soh.SalesOrderID, sod.LineTotal
FROM Sales.SalesOrderHeader soh
RIGHT JOIN Sales.SalesOrderDetail sod
ON soh.SalesOrderID = sod.SalesOrderID
WHERE YEAR(soh.OrderDate) = '2014'
ORDER BY soh.SalesOrderID, MONTH(soh.OrderDate), sod.LineTotal DESC

--6. Repeat Customers
--Scenario: The marketing team wants a list of customers who have placed more than one order.

Select soh.CustomerID, COUNT(soh.SalesOrderNumber) As Order_Counts
From Sales.SalesOrderHeader soh
Group By CustomerID
Having COUNT(soh.SalesOrderNumber) > 1
Order By Order_Counts Desc

--7. Popular Product Categories by Region
--Scenario: Management wants to know which product categories are most purchased in each sales territory.

Select st.Name As Territoy_Name, pc.Name As Category_Name, COUNT(*) As Total_Orders, SUM(sod.LineTotal) As Total_Sales From Sales.SalesOrderDetail sod
Inner Join Sales.SalesOrderHeader soh On sod.SalesOrderID = soh.SalesOrderID
Inner Join Sales.SalesTerritory st On soh.TerritoryID = st.TerritoryID
Inner Join Production.Product p On sod.ProductID = p.ProductID
Inner Join Production.ProductSubcategory psc On psc.ProductSubcategoryID = p.ProductSubcategoryID
Inner Join Production.ProductCategory pc On pc.ProductCategoryID = psc.ProductCategoryID
Group By st.Name, pc.Name
Order By st.Name, Total_Sales Desc
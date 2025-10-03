Use AdventureWorks2019

--Scenario 1
--Rank products within each subcategory based on their list price, highest to lowest.

Select 
	ProductSubcategoryID, 
	Name, 
	ListPrice, 
	RANK() OVER(PARTITION BY ProductSubcategoryID ORDER BY ListPrice DESC) AS Rank_Products
From Production.Product
Where ProductSubcategoryID Is Not Null

--Scenario 2
--Find all employees who are managers (i.e., have subordinates), and return only those who have more than 3 people reporting to them.

Select * From HumanResources.Employee

WITH ManagerSubordinates AS (
    SELECT 
        ManagerID = manager.BusinessEntityID,
        COUNT(*) AS NumSubordinates
    FROM 
        HumanResources.Employee AS employee
    JOIN 
        HumanResources.Employee AS manager 
        ON employee.OrganizationNode.GetAncestor(1) = manager.OrganizationNode
    GROUP BY 
        manager.BusinessEntityID
)
SELECT 
    e.BusinessEntityID,
    e.JobTitle,
    ms.NumSubordinates
FROM 
    ManagerSubordinates ms
JOIN 
    HumanResources.Employee e ON e.BusinessEntityID = ms.ManagerID
WHERE 
    ms.NumSubordinates > 3

-- Scenario 3
-- List all sales orders along with customer first and last names and the order date.

Select 
	soh.SalesOrderNumber, 
	CONCAT(per.FirstName,' ',per.LastName) As Full_Name, soh.TotalDue, 
	soh.OrderDate
From Sales.SalesOrderHeader soh
Inner Join Sales.Customer cus
	On soh.CustomerID = cus.CustomerID
Inner Join Person.Person per
	On cus.PersonID = per.BusinessEntityID

-- Scenario 4
-- Get a list of all products sold in 2013 with product name, quantity ordered, and line total.

Select 
	YEAR(soh.OrderDate) AS 'Year' ,
	prod.Name, sod.OrderQty,
	sod.LineTotal 
From Sales.SalesOrderDetail sod
Left Join Sales.SalesOrderHeader soh
	On sod.SalesOrderID = soh.SalesOrderID
Left Join Production.Product prod
	On sod.ProductID = prod.ProductID
Where YEAR(soh.OrderDate) = 2013

-- Scenario 5
-- Display a list of employees and the departments they are currently working in.

Select 
	deptt.Name, deptt.GroupName, 
	CONCAT(per.FirstName, ' ', per.MiddleName, ' ', per.LastName) AS EmployeeName, 
	edh.EndDate 
From HumanResources.EmployeeDepartmentHistory edh
Join HumanResources.Department deptt
	On edh.DepartmentID = deptt.DepartmentID
Join Person.Person per
	On per.BusinessEntityID = edh.BusinessEntityID
Where edh.EndDate Is Null

-- Scenario 6
-- Find all red-colored products that are currently for sale and belong to a valid subcategory.

Select sub.Name, * From Production.Product pro
Join Production.ProductSubcategory sub
On pro.ProductSubcategoryID = sub.ProductSubcategoryID
Where Color = 'Red'

-- Scenario 7
-- Rank salespersons based on their total sales in 2014 and return the top 5 performers.

	Select Top 5 sp.BusinessEntityID, 
		CONCAT(p.FirstName,' ',p.MiddleName,' ',p.LastName) As Full_Name, 
		SUM(soh.TotalDue) AS TotalSales,
		RANK() OVER(Partition By sp.BusinessEntityID Order By SUM(soh.TotalDue)) As RankSalesPerson
	From Sales.SalesPerson sp
	Join Person.Person p
		On sp.BusinessEntityID = p.BusinessEntityID
	Join Sales.SalesOrderHeader soh
		On sp.BusinessEntityID = soh.SalesPersonID
	Where YEAR(soh.OrderDate) = 2014
	Group By sp.BusinessEntityID, p.FirstName, p.MiddleName, p.LastName
	Order By TotalSales Desc
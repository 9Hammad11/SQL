Use AdventureWorks2019

--1. Sales Territory Performance
-- Scenario: The sales director wants a report showing total revenue and number of orders for each sales territory to identify underperforming regions.

Select st.Name, st.CountryRegionCode, SUM(st.SalesYTD) As Total_Revenue, COUNT(soh.SalesOrderID) As Total_Orders 
From Sales.SalesOrderHeader soh
Join Sales.SalesTerritory st
	On soh.TerritoryID = st.TerritoryID
Group By st.Name, st.CountryRegionCode
Order By Total_Orders

--2. Best-Selling Products
--Scenario: The product team wants to know which products have generated the highest total quantity sold across all orders this year to plan stock replenishment.

Select pod.ProductNumber, pod.Name, COUNT(sod.OrderQty) As Highest_Total_Quantity, YEAR(pod.SellStartDate) As Year 
From Sales.SalesOrderDetail sod
Join Production.Product pod
	On sod.ProductID = pod.ProductID
Group By pod.Name, pod.ProductNumber, YEAR(pod.SellStartDate)
Order By Highest_Total_Quantity Desc

--3. Employee Tenure by Department
-- Scenario: HR needs to rank employees by their hire date within each department to identify the most experienced staff for leadership programs.

Select deptt.Name, deptt.GroupName, emp.JobTitle, emp.Gender, emp.HireDate
	,RANK() OVER(PARTITION BY deptt.Name ORDER BY emp.HireDate) As Most_Experienced_Staff
From HumanResources.Employee emp
Join HumanResources.EmployeeDepartmentHistory edh
	On emp.BusinessEntityID = edh.BusinessEntityID
Join HumanResources.Department deptt
	On deptt.DepartmentID = edh.DepartmentID
Group By deptt.Name, deptt.GroupName, emp.JobTitle, emp.Gender, emp.HireDate

--4. High-Spending Customers
-- Scenario: Marketing wants a list of customers whose total spending is above average, for targeting a loyalty rewards campaign.

Select DISTINCT(soh.CustomerID), SUM(soh.TotalDue) As Total_Spending_Amount
From Sales.SalesOrderHeader soh
Join Sales.Customer cus
	On soh.CustomerID = cus.CustomerID
Where soh.TotalDue > (Select AVG(soh.TotalDue) As Average_Spending_Amount From Sales.SalesOrderHeader soh)
Group By soh.CustomerID
Order By Total_Spending_Amount Desc

--5. Monthly Revenue Trend
--Scenario: The finance department is analyzing monthly sales trends for the last 12 months to identify peak and low seasons.

Select MONTH(soh.OrderDate) As Month_Number, SUM(soh.TotalDue) As Total_Sales
From Sales.SalesOrderHeader soh
Group By MONTH(soh.OrderDate)
Order By Month_Number

--6. Product Category Contribution
-- Scenario: The category managers need to know how much revenue each product category contributes to the company's total sales.

Select pro.ProductNumber, pro.Name, psc.Name, pca.Name, SUM(sod.LineTotal) As Total_Revenue_By_Product_Category 
From Production.Product pro
Join Production.ProductSubcategory psc
	On pro.ProductSubcategoryID = psc.ProductSubcategoryID
Join Production.ProductCategory pca
	On psc.ProductCategoryID = pca.ProductCategoryID
Join Sales.SalesOrderDetail sod
	On pro.ProductID = sod.ProductID
Group By pro.ProductNumber, pro.Name, psc.Name, pca.Name
Order By Total_Revenue_By_Product_Category Desc

--7. Repeat vs New Customers
--Scenario: Business analysts want to compare revenue from first-time buyers versus repeat customers for the current quarter.

WITH CustomerOrderStats AS (
    SELECT 
        soh.CustomerID,
        COUNT(*) AS TotalOrders,
        SUM(CASE 
            WHEN DATEPART(QUARTER, soh.OrderDate) = DATEPART(QUARTER, soh.OrderDate)
                 AND YEAR(soh.OrderDate) = YEAR(soh.OrderDate)
            THEN soh.TotalDue 
            ELSE 0 
        END) AS CurrentQuarterRevenue
    FROM 
        Sales.SalesOrderHeader soh
    GROUP BY 
        soh.CustomerID
)

SELECT 
    CASE 
        WHEN TotalOrders = 1 THEN 'First-Time Buyer'
        ELSE 'Repeat Customer'
    END AS CustomerType,
    SUM(CurrentQuarterRevenue) AS TotalRevenue
FROM 
    CustomerOrderStats
WHERE 
    CurrentQuarterRevenue > 0
GROUP BY 
    CASE 
        WHEN TotalOrders = 1 THEN 'First-Time Buyer'
        ELSE 'Repeat Customer'
    END

--8. Detecting Duplicate Customer Records
--Scenario: Data quality team needs to identify possible duplicate customer entries based on similar names or email patterns.

Select CONCAT(per.FirstName, '' , per.MiddleName, '', per.LastName) As Full_Name, EmailPromotion As Email_Patterns, COUNT(*) As Duplicate_Counts 
From Sales.Customer cus
Join Person.Person per
On cus.CustomerID = per.BusinessEntityID
Group By CONCAT(per.FirstName, '' , per.MiddleName, '', per.LastName), EmailPromotion
Having COUNT(*) > 1
Order By Duplicate_Counts

--9. Order Fulfillment Delay
-- Scenario: Logistics team needs a report on orders that took more than 7 days to ship after being placed, to evaluate process inefficiencies.

Select soh.SalesOrderID, soh.OrderDate, soh.ShipDate, DATEDIFF(DAY,OrderDate,ShipDate) As Days_Difference
From Sales.SalesOrderHeader soh
Where DATEDIFF(DAY,OrderDate,ShipDate) > 7
Order By SalesOrderID Desc

--10. Sales Performance by Salesperson
-- Scenario: The VP of Sales wants a leaderboard of salespeople based on their total sales this quarter to determine bonuses.

Select 
	sp.BusinessEntityID,soh.SalesPersonID As Sales_People, 
	emp.JobTitle, SUM(soh.TotalDue) As Total_Sales,
	RANK() OVER (ORDER BY SUM(soh.TotalDue) DESC) AS SalesRank
From 
	Sales.SalesOrderHeader soh
Join 
	Sales.SalesPerson sp
	On soh.TerritoryID = sp.TerritoryID
Join 
	HumanResources.Employee emp
	On sp.BusinessEntityID = emp.BusinessEntityID
WHERE 
    DATEPART(QUARTER, soh.OrderDate) = DATEPART(QUARTER, soh.OrderDate) AND
    YEAR(soh.OrderDate) = YEAR(soh.OrderDate)
Group By 
	sp.BusinessEntityID, soh.SalesPersonID, emp.JobTitle
Order By 
	Total_Sales Desc
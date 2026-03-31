-- Test SQL Script for SQL Optimizer
-- This script contains various optimization opportunities

-- Test 1: DATEDIFF optimization
SELECT * FROM Orders 
WHERE DATEDIFF(day, OrderDate, '2024-01-01') = 0
AND DATEDIFF(day, '2023-01-01', OrderDate) > 0

-- Test 2: ISNULL optimization
SELECT CustomerID, CustomerName
FROM Customers 
WHERE ISNULL(CustomerName, '') <> ''
AND ISNULL(Status, 0) <> 0

-- Test 3: Implicit JOIN optimization
SELECT o.OrderID, c.CustomerName
FROM Orders o, Customers c
WHERE o.CustomerID = c.CustomerID

-- Test 4: Function in WHERE clause
SELECT * FROM Products
WHERE UPPER(ProductName) = 'LAPTOP'

-- Test 5: SELECT * optimization
SELECT * FROM Orders
WHERE OrderDate > '2024-01-01'

-- Test 6: Complex scenario
INSERT INTO OrderHistory
SELECT o.OrderID, o.OrderDate, c.CustomerName, 
       CASE WHEN ISNULL(o.TotalAmount, 0) <> 0 THEN o.TotalAmount ELSE 0 END
FROM Orders o, Customers c
WHERE o.CustomerID = c.CustomerID
AND DATEDIFF(day, o.OrderDate, GETDATE()) > 30
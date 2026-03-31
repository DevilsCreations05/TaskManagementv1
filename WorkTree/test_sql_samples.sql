-- Test SQL samples for SQL Optimizer

-- Sample 1: DATEDIFF optimization
SELECT * FROM Orders 
WHERE DATEDIFF(day, OrderDate, '2024-01-01') = 0;

-- Sample 2: ISNULL optimization
SELECT * FROM Customers 
WHERE ISNULL(CustomerName, '') <> '';

-- Sample 3: Implicit JOIN conversion
SELECT o.OrderID, c.CustomerName 
FROM Orders o, Customers c 
WHERE o.CustomerID = c.CustomerID;

-- Sample 4: WHERE clause function optimization
SELECT * FROM Products 
WHERE UPPER(ProductName) = 'LAPTOP';

-- Sample 5: COUNT(*) optimization
SELECT COUNT(*) FROM Orders 
WHERE OrderDate > '2024-01-01';

-- Sample 6: Stored Procedure with optimizations
CREATE PROCEDURE GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SELECT o.OrderID, o.OrderDate, c.CustomerName
    FROM Orders o, Customers c
    WHERE o.CustomerID = c.CustomerID 
    AND o.CustomerID = @CustomerID
    AND DATEDIFF(day, o.OrderDate, GETDATE()) < 30;
END

-- Sample 7: Complex query with multiple optimization opportunities
SELECT DISTINCT c.CustomerName, 
       ISNULL(c.City, ''),
       COUNT(*) as OrderCount
FROM Customers c, Orders o
WHERE c.CustomerID = o.CustomerID
AND UPPER(c.Country) = 'USA'
AND DATEDIFF(day, o.OrderDate, GETDATE()) <= 365
GROUP BY c.CustomerName, c.City;
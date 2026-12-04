
CREATE DATABASE SalesAnalyticsDB;

USE SalesAnalyticsDB;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE Sales (
    sale_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    quantity INT,
    sale_amount DECIMAL(10,2),
    sale_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer VALUES
(1, 'Rahul', 'Chennai'),
(2, 'Priya', 'Madurai'),
(3, 'Arun', 'Coimbatore'),
(4, 'Divya', 'Chennai'),
(5, 'Kumar', 'Salem');

INSERT INTO Product VALUES
(101, 'Laptop', 'Electronics', 50000),
(102, 'Mobile', 'Electronics', 20000),
(103, 'Chair', 'Furniture', 3000),
(104, 'Table', 'Furniture', 5000),
(105, 'Headphones', 'Accessories', 2000);

INSERT INTO Sales VALUES
(1, 1, 101, 1, 50000, '2026-12-01'),
(2, 2, 102, 2, 40000, '2026-12-02'),
(3, 3, 103, 3, 9000, '2026-12-03'),
(4, 1, 104, 2, 10000, '2026-12-04'),
(5, 4, 105, 5, 10000, '2026-12-05'),
(6, 2, 101, 1, 50000, '2026-12-06'),
(7, 5, 102, 1, 20000, '2026-12-07');

-- 1. Apply Aggregate Functions
SELECT COUNT(*) AS Total_Sales FROM Sales;

SELECT SUM(sale_amount) AS Total_Revenue FROM Sales;

SELECT AVG(sale_amount) AS Average_Sales FROM Sales;

SELECT MIN(sale_amount) AS Minimum_Sale FROM Sales;

SELECT MAX(sale_amount) AS Maximum_Sale FROM Sales;

-- 2. Generate Total Sales Report
SELECT 
    COUNT(*) AS Number_Of_Sales,
    SUM(quantity) AS Total_Quantity,
    SUM(sale_amount) AS Total_Sales
FROM Sales;

-- 3. Find Top Customers Based on Purchase Amount
SELECT 
    c.customer_name,
    SUM(s.sale_amount) AS Total_Purchase
FROM Customer c
JOIN Sales s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY Total_Purchase DESC;

-- 4. Identify Best-Selling Products
SELECT 
    p.product_name,
    SUM(s.quantity) AS Total_Quantity_Sold
FROM Product p
JOIN Sales s ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name
ORDER BY Total_Quantity_Sold DESC;

-- 5. Category-Wise Sales Analysis
SELECT 
    p.category,
    SUM(s.sale_amount) AS Category_Sales,
    SUM(s.quantity) AS Total_Quantity
FROM Product p
JOIN Sales s ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY Category_Sales DESC;

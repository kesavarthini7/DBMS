
CREATE DATABASE AdvancedSQLDB;
USE AdvancedSQLDB;

-- Create Customer Table
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(30)
);

-- Create Product Table
CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(30),
    price DECIMAL(10,2)
);

-- Create Orders Table
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- Insert Customer Details
INSERT INTO Customer VALUES
(1, 'Rahul', 'Chennai'),
(2, 'Priya', 'Madurai'),
(3, 'Arun', 'Coimbatore'),
(4, 'Divya', 'Salem'),
(5, 'Kumar', 'Trichy');

-- Insert Product Details
INSERT INTO Product VALUES
(101, 'Laptop', 'Electronics', 50000),
(102, 'Mobile', 'Electronics', 20000),
(103, 'Chair', 'Furniture', 3000),
(104, 'Table', 'Furniture', 5000),
(105, 'Watch', 'Accessories', 2000);

-- Insert Order Details
INSERT INTO Orders VALUES
(1, 1, 101, 2),
(2, 2, 102, 3),
(3, 3, 103, 5),
(4, 1, 104, 2),
(5, 4, 105, 4),
(6, 2, 101, 1),
(7, 5, 102, 2);

-- 1. Find Products Above Average Price
SELECT product_name, price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

-- 2. Find the Most Expensive Product
SELECT product_name, price
FROM Product
WHERE price = (SELECT MAX(price) FROM Product);

-- 3. Find Customers with Maximum Purchases
SELECT customer_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    GROUP BY customer_id
    HAVING SUM(quantity) = (
        SELECT MAX(total_quantity)
        FROM (
            SELECT SUM(quantity) AS total_quantity
            FROM Orders
            GROUP BY customer_id
        ) AS T
    )
);

-- 4. Find Customers Who Purchased Electronics
SELECT customer_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE product_id IN (
        SELECT product_id
        FROM Product
        WHERE category = 'Electronics'
    )
);

-- 5. Find Products Costing More Than 10000
SELECT product_name, price
FROM Product
WHERE price > 10000;

-- 6. Calculate Total Purchase Amount of Each Customer
SELECT
    Customer.customer_name,
    SUM(Orders.quantity * Product.price) AS Total_Amount
FROM Customer
JOIN Orders ON Customer.customer_id = Orders.customer_id
JOIN Product ON Orders.product_id = Product.product_id
GROUP BY Customer.customer_id, Customer.customer_name;

-- 7. Advanced SQL Report
SELECT
    Customer.customer_name,
    Customer.city,
    COUNT(Orders.order_id) AS Total_Orders,
    SUM(Orders.quantity) AS Total_Quantity,
    SUM(Orders.quantity * Product.price) AS Total_Purchase
FROM Customer
JOIN Orders ON Customer.customer_id = Orders.customer_id
JOIN Product ON Orders.product_id = Product.product_id
GROUP BY Customer.customer_id, Customer.customer_name, Customer.city
ORDER BY Total_Purchase DESC;

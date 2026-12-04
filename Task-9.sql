CREATE DATABASE SafetyStockDB;

USE SafetyStockDB;

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    lead_time INT,
    service_level DECIMAL(5,2)
);

CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity_sold INT,
    transaction_date DATETIME,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

CREATE TABLE Safety_Stock (
    product_id INT PRIMARY KEY,
    average_demand DECIMAL(10,2),
    demand_std_dev DECIMAL(10,2),
    safety_stock DECIMAL(10,2),
    reorder_level DECIMAL(10,2),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Product VALUES
(1, 'Laptop', 5, 95.00),
(2, 'Mobile Phone', 3, 95.00),
(3, 'Keyboard', 4, 90.00),
(4, 'Mouse', 2, 90.00),
(5, 'Monitor', 6, 95.00);

INSERT INTO Transactions
(product_id, quantity_sold, transaction_date)
VALUES
(1, 10, NOW()),
(1, 15, NOW()),
(1, 12, NOW()),
(2, 20, NOW()),
(2, 25, NOW()),
(2, 18, NOW()),
(3, 8, NOW()),
(3, 10, NOW()),
(3, 12, NOW()),
(4, 15, NOW()),
(4, 18, NOW()),
(4, 20, NOW()),
(5, 5, NOW()),
(5, 8, NOW()),
(5, 10, NOW());

SELECT * FROM Product;

SELECT * FROM Transactions;

-- Calculate Average Demand and Standard Deviation

SELECT
    product_id,
    AVG(quantity_sold) AS average_demand,
    STDDEV_POP(quantity_sold) AS demand_std_dev
FROM Transactions
GROUP BY product_id;

-- Calculate Safety Stock and Reorder Level

INSERT INTO Safety_Stock
(product_id, average_demand, demand_std_dev,
 safety_stock, reorder_level)
SELECT
    p.product_id,
    AVG(t.quantity_sold),
    STDDEV_POP(t.quantity_sold),
    CEIL(1.65 * STDDEV_POP(t.quantity_sold) * SQRT(p.lead_time)),
    CEIL(
        AVG(t.quantity_sold) * p.lead_time +
        1.65 * STDDEV_POP(t.quantity_sold) * SQRT(p.lead_time)
    )
FROM Product p
JOIN Transactions t
ON p.product_id = t.product_id
GROUP BY p.product_id, p.lead_time;

-- Display Safety Stock Details

SELECT
    p.product_name,
    s.average_demand,
    s.demand_std_dev,
    s.safety_stock,
    s.reorder_level
FROM Product p
JOIN Safety_Stock s
ON p.product_id = s.product_id;

-- Update Transaction

UPDATE Transactions
SET quantity_sold = 22
WHERE transaction_id = 1;

-- Delete Transaction

DELETE FROM Transactions
WHERE transaction_id = 15;

-- Check High Safety Stock Products

SELECT *
FROM Safety_Stock
WHERE safety_stock > 10;

-- Display Total Sales Quantity

SELECT
    product_id,
    SUM(quantity_sold) AS total_demand
FROM Transactions
GROUP BY product_id;
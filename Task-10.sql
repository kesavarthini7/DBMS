CREATE DATABASE SpatialDemandDB;

USE SpatialDemandDB;

CREATE TABLE Property (
    property_id INT PRIMARY KEY,
    property_name VARCHAR(100),
    property_type VARCHAR(50),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    location_name VARCHAR(100)
);

CREATE TABLE Property_Transaction (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    transaction_date DATE,
    transaction_amount DECIMAL(12,2),
    demand_value INT,
    FOREIGN KEY (property_id) REFERENCES Property(property_id)
);

CREATE TABLE Demand_Analysis (
    analysis_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    average_demand DECIMAL(10,2),
    total_transactions INT,
    demand_level VARCHAR(30),
    analysis_date DATE,
    FOREIGN KEY (property_id) REFERENCES Property(property_id)
);

INSERT INTO Property VALUES
(1, 'Green Residency', 'Residential', 13.082700, 80.270700, 'Chennai'),
(2, 'City Mall', 'Commercial', 13.060400, 80.249600, 'T Nagar'),
(3, 'Lake View Homes', 'Residential', 13.035800, 80.210100, 'Guindy'),
(4, 'Royal Apartments', 'Residential', 13.047500, 80.209000, 'Velachery'),
(5, 'Business Tower', 'Commercial', 13.087800, 80.278500, 'Anna Nagar');

INSERT INTO Property_Transaction
(property_id, transaction_date, transaction_amount, demand_value)
VALUES
(1, '2026-11-01', 5000000, 20),
(1, '2026-11-05', 5500000, 25),
(1, '2026-11-10', 5200000, 22),
(2, '2026-11-02', 8000000, 35),
(2, '2026-11-06', 8500000, 40),
(2, '2026-11-12', 8200000, 38),
(3, '2026-11-03', 4500000, 15),
(3, '2026-11-08', 4800000, 18),
(3, '2026-11-15', 4700000, 20),
(4, '2026-11-04', 6000000, 28),
(4, '2026-11-09', 6200000, 30),
(4, '2026-11-16', 6100000, 32),
(5, '2026-11-05', 9000000, 45),
(5, '2026-11-11', 9500000, 50),
(5, '2026-11-18', 9200000, 48);

-- Display Property Details

SELECT * FROM Property;

-- Display Transaction Details

SELECT * FROM Property_Transaction;

-- Calculate Average Demand

SELECT
    p.property_name,
    p.location_name,
    AVG(t.demand_value) AS average_demand,
    COUNT(t.transaction_id) AS total_transactions
FROM Property p
JOIN Property_Transaction t
ON p.property_id = t.property_id
GROUP BY p.property_id, p.property_name, p.location_name;

-- Calculate Total Transaction Amount

SELECT
    property_id,
    SUM(transaction_amount) AS total_amount
FROM Property_Transaction
GROUP BY property_id;

-- Calculate Spatial Distance Between Properties

SELECT
    a.property_name AS property_1,
    b.property_name AS property_2,
    ROUND(
        6371 * ACOS(
            LEAST(1, GREATEST(-1,
                COS(RADIANS(a.latitude)) *
                COS(RADIANS(b.latitude)) *
                COS(RADIANS(b.longitude - a.longitude)) +
                SIN(RADIANS(a.latitude)) *
                SIN(RADIANS(b.latitude))
            ))
        ), 2
    ) AS distance_km
FROM Property a
JOIN Property b
ON a.property_id < b.property_id;

-- Insert Demand Analysis

INSERT INTO Demand_Analysis
(property_id, average_demand, total_transactions,
 demand_level, analysis_date)
SELECT
    p.property_id,
    AVG(t.demand_value),
    COUNT(t.transaction_id),
    CASE
        WHEN AVG(t.demand_value) >= 35 THEN 'High Demand'
        WHEN AVG(t.demand_value) >= 20 THEN 'Medium Demand'
        ELSE 'Low Demand'
    END,
    CURDATE()
FROM Property p
JOIN Property_Transaction t
ON p.property_id = t.property_id
GROUP BY p.property_id;

-- Display Demand Analysis

SELECT
    p.property_name,
    p.location_name,
    d.average_demand,
    d.total_transactions,
    d.demand_level
FROM Property p
JOIN Demand_Analysis d
ON p.property_id = d.property_id;

-- Update Transaction Details

UPDATE Property_Transaction
SET demand_value = 30
WHERE transaction_id = 1;

-- Delete Transaction

DELETE FROM Property_Transaction
WHERE transaction_id = 15;

-- Display High Demand Properties

SELECT *
FROM Demand_Analysis
WHERE demand_level = 'High Demand';

-- Display Monthly Demand

SELECT
    MONTH(transaction_date) AS month_number,
    AVG(demand_value) AS monthly_average_demand
FROM Property_Transaction
GROUP BY MONTH(transaction_date);
# 1. Create Database

CREATE DATABASE upi_analytics;

USE upi_analytics;

# 2. Create Tables

-- users table 

CREATE TABLE Users (
    id INT PRIMARY KEY,
    user_name VARCHAR(100),
    bank_name VARCHAR(100),
    created_at DATETIME
);

-- merchants table

CREATE TABLE Merchants (
    id INT PRIMARY KEY,
    merchant_name VARCHAR(100),
    category VARCHAR(100),
    created_at DATETIME
);

-- transactions table

CREATE TABLE Transactions (
    id INT PRIMARY KEY,
    transaction_id VARCHAR(50),
    sender_id INT,
    receiver_id INT,
    merchant_id INT,
    amount DECIMAL(10,2),
    status VARCHAR(20),
    failure_reason VARCHAR(100),
    bank_name VARCHAR(50),
    transaction_type VARCHAR(20),
    transaction_time DATETIME
);

# 3. Insert Sample Data

-- Users Data

INSERT INTO Users VALUES
(1,'User_1','ICICI','2025-04-14'),
(2,'User_2','ICICI','2024-04-29'),
(3,'User_3','Axis','2024-02-11'),
(4,'User_4','ICICI','2026-06-02'),
(5,'User_5','HDFC','2026-03-16'),
(6,'User_6','SBI','2025-04-10'),
(7,'User_7','Axis','2024-07-24'),
(8,'User_8','ICICI','2024-11-20'),
(9,'User_9','Axis','2023-11-12'),
(10,'User_10','HDFC','2025-07-23'),
(11,'User_11','ICICI','2023-10-11'),
(12,'User_12','SBI','2024-04-18'),
(13,'User_13','HDFC','2024-11-26'),
(14,'User_14','SBI','2026-01-26'),
(15,'User_15','Axis','2023-11-07'),
(16,'User_16','HDFC','2025-12-05'),
(17,'User_17','ICICI','2026-05-07'),
(18,'User_18','SBI','2024-01-10'),
(19,'User_19','SBI','2025-08-27'),
(20,'User_20','HDFC','2025-09-14');

INSERT INTO Merchants VALUES
(1,'Merchant_1','Food','2023-01-01'),
(2,'Merchant_2','Retail','2023-01-15'),
(3,'Merchant_3','Travel','2023-02-10'),
(4,'Merchant_4','Utilities','2023-02-25'),
(5,'Merchant_5','Food','2023-03-05'),
(6,'Merchant_6','Retail','2023-03-20'),
(7,'Merchant_7','Travel','2023-04-08'),
(8,'Merchant_8','Utilities','2023-04-22'),
(9,'Merchant_9','Food','2023-05-10'),
(10,'Merchant_10','Retail','2023-05-25'),
(11,'Merchant_11','Travel','2023-06-12'),
(12,'Merchant_12','Utilities','2023-06-30'),
(13,'Merchant_13','Food','2023-07-14'),
(14,'Merchant_14','Retail','2023-07-29'),
(15,'Merchant_15','Travel','2023-08-10'),
(16,'Merchant_16','Utilities','2023-08-25'),
(17,'Merchant_17','Food','2023-09-07'),
(18,'Merchant_18','Retail','2023-09-20'),
(19,'Merchant_19','Travel','2023-10-05'),
(20,'Merchant_20','Utilities','2023-10-28');

INSERT INTO Transactions VALUES
(1,'TXN00001',1,2,1,500,'SUCCESS',NULL,'SBI','P2P','2025-06-01 10:15:00'),
(2,'TXN00002',3,4,2,1200,'FAILED','Network Error','HDFC','P2M','2025-06-01 11:20:00'),
(3,'TXN00003',5,6,3,2500,'SUCCESS',NULL,'ICICI','P2M','2025-06-01 12:30:00'),
(4,'TXN00004',7,8,4,800,'FAILED','Timeout','Axis','P2P','2025-06-01 13:10:00'),
(5,'TXN00005',9,10,5,15000,'SUCCESS',NULL,'SBI','P2M','2025-06-01 14:05:00'),
(6,'TXN00006',11,12,6,300,'FAILED','Insufficient Balance','HDFC','P2P','2025-06-01 15:40:00'),
(7,'TXN00007',13,14,7,700,'SUCCESS',NULL,'ICICI','P2M','2025-06-01 16:50:00'),
(8,'TXN00008',15,16,8,4500,'SUCCESS',NULL,'Axis','P2M','2025-06-01 17:25:00'),
(9,'TXN00009',17,18,9,200,'FAILED','Bank Issue','SBI','P2P','2025-06-01 18:10:00'),
(10,'TXN00010',19,20,10,6000,'SUCCESS',NULL,'HDFC','P2M','2025-06-01 19:15:00');

# MODULE 1: DATA PREPARATION

-- Remove NULL values

UPDATE Transactions
SET failure_reason = 'NA' 
WHERE failure_reason IS NULL
AND id > 0;

-- Check Duplicates

SELECT transaction_id, COUNT(*)
FROM Transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- Invalid Records

DELETE FROM Transactions
WHERE status NOT IN ('SUCCESS','FAILED')
AND id > 0;

-- Standardize Status

UPDATE Transactions
SET status = UPPER(TRIM(status))
WHERE id > 0;

UPDATE Transactions
SET transaction_time = STR_TO_DATE(transaction_time, '%Y-%m-%d %H:%i:%s')
WHERE id > 0;

UPDATE Merchants
SET merchant_name = TRIM(UPPER(merchant_name))
WHERE id > 0;

 # MODULE 2: SUCCESS / FAILURE ANALYSIS
 
-- Success vs Failure Rate

SELECT
    status,
    COUNT(*) AS total_transactions,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Transactions), 2) AS percentage
FROM Transactions
GROUP BY status;

-- Failure by Reason

SELECT
    failure_reason,
    COUNT(*) AS failure_count
FROM Transactions
WHERE status = 'FAILED'
GROUP BY failure_reason
ORDER BY failure_count DESC;

-- Failure by Bank

SELECT
    bank_name,
    COUNT(*) AS total_txns,
    SUM(status='FAILED') AS failed_txns,
    ROUND(SUM(status='FAILED')*100.0/COUNT(*),2) AS failure_rate
FROM Transactions
GROUP BY bank_name;

-- Failure by Transaction Type

SELECT
    transaction_type,
    COUNT(*) AS total_txns,
    SUM(status='FAILED') AS failed_txns,
    ROUND(SUM(status='FAILED')*100.0/COUNT(*),2) AS failure_rate
FROM Transactions
GROUP BY transaction_type;

-- Trend Over Time (Daily)

SELECT
    DATE(transaction_time) AS date,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY date
ORDER BY date;

# MODULE 3: PEAK TRAFFIC DETECTION

-- Hourly Transactions

SELECT
    HOUR(transaction_time) AS hour,
    COUNT(*) AS txn_count
FROM Transactions
GROUP BY hour
ORDER BY txn_count DESC;

-- Daily Traffic

SELECT
    DATE(transaction_time) AS day,
    COUNT(*) AS total
FROM Transactions
GROUP BY day;

-- Weekly Traffic

SELECT
    WEEK(transaction_time) AS week_number,
    COUNT(*) AS total_txn
FROM Transactions
GROUP BY week_number;

-- Peak Hours

SELECT
    HOUR(transaction_time) AS hour,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY hour
ORDER BY total_transactions DESC;

-- Peak Day

SELECT
    DATE(transaction_time) AS date,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY date
ORDER BY total_transactions DESC;

-- Day of week Pattern 

SELECT
    DAYNAME(transaction_time) AS day,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY day
ORDER BY total_transactions DESC;

-- Weekly pattern

SELECT
    WEEK(transaction_time) AS week_number,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY week_number;

-- Monthly Pattern

SELECT
    MONTH(transaction_time) AS month,
    COUNT(*) AS total_transactions
FROM Transactions
GROUP BY month;

# MODULE 4: MERCHANT PERFORMANCE

-- Total Transaction volume & Value per Merchant

SELECT
    m.merchant_name,
    COUNT(t.id) AS total_transactions,
    SUM(t.amount) AS total_value,
    AVG(t.amount) AS avg_transaction_value
FROM Transactions t
JOIN Merchants m 
ON t.merchant_id = m.id
GROUP BY m.merchant_name
ORDER BY total_value DESC;

-- Merchant Success/failure Rate

SELECT
    m.merchant_name,
    COUNT(*) AS total_txn,
    SUM(CASE WHEN t.status = 'SUCCESS' THEN 1 ELSE 0 END) AS success_txn,
    SUM(CASE WHEN t.status = 'FAILED' THEN 1 ELSE 0 END) AS failed_txn,
    ROUND(SUM(CASE WHEN t.status='SUCCESS' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) AS success_rate,
    ROUND(SUM(CASE WHEN t.status='FAILED' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) AS failure_rate
FROM Transactions t
JOIN Merchants m 
ON t.merchant_id = m.id
GROUP BY m.merchant_name;

-- TOP PERFORMING MERCHANTS

SELECT
    m.merchant_name,
    SUM(t.amount) AS total_revenue
FROM Transactions t
JOIN Merchants m ON t.merchant_id = m.id
GROUP BY m.merchant_name
ORDER BY total_revenue DESC
LIMIT 5;

-- UNDERPERFORMING MERCHANTS

SELECT
    m.merchant_name,
    COUNT(*) AS total_txn,
    SUM(CASE WHEN t.status='FAILED' THEN 1 ELSE 0 END) AS failed_txn
FROM Transactions t
JOIN Merchants m 
ON t.merchant_id = m.id
GROUP BY m.merchant_name
ORDER BY failed_txn DESC;

# MODULE 5: FRAUD DETECTION

-- High Frequency Transactions

SELECT
    sender_id,
    COUNT(*) AS txn_count
FROM Transactions
GROUP BY sender_id
HAVING COUNT(*) > 5;

-- Repeated Failed Transactions

SELECT
    sender_id,
    COUNT(*) AS failed_attempts
FROM Transactions
WHERE status = 'FAILED'
GROUP BY sender_id
HAVING COUNT(*) >= 3;

-- High Value Transactions

SELECT *
FROM Transactions
WHERE amount > 20000;

-- Flag Suspicious Transactions

SELECT
    transaction_id,
    sender_id,
    amount,
    status,
    CASE 
        WHEN amount > 20000 THEN 'HIGH_VALUE'
        WHEN status = 'FAILED' THEN 'FAILED_TXN'
        ELSE 'NORMAL'
    END AS fraud_flag
FROM Transactions;

-- User-Level Fraud Flag

SELECT
    sender_id,
    COUNT(*) AS total_txns,
    SUM(status='FAILED') AS failed_txns,
    SUM(amount) AS total_amount,
    CASE 
        WHEN COUNT(*) > 5 THEN 'HIGH_FREQUENCY'
        WHEN SUM(status='FAILED') >= 3 THEN 'REPEATED_FAILURE'
        WHEN SUM(amount) > 50000 THEN 'HIGH_VALUE_USER'
        ELSE 'NORMAL'
    END AS risk_flag
FROM Transactions
GROUP BY sender_id;

-- Rule-Based Detection 

SELECT
    sender_id,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_amount,
    SUM(status='FAILED') AS failed_txn
FROM Transactions
GROUP BY sender_id
HAVING 
    txn_count > 5
    OR total_amount > 50000
    OR failed_txn >= 3;
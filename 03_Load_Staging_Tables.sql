-- =====================================================
-- Script: 03_Load_Staging_Tables.sql
-- Purpose: Load data from source to staging tables
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Extracts data from Northwind source tables
--              and loads into staging tables
-- =====================================================

-- Clear existing staging data (if re-running the script)
TRUNCATE TABLE staging_order_details CASCADE;
TRUNCATE TABLE staging_orders CASCADE;
TRUNCATE TABLE staging_products CASCADE;
TRUNCATE TABLE staging_customers CASCADE;
TRUNCATE TABLE staging_employees CASCADE;
TRUNCATE TABLE staging_categories CASCADE;
TRUNCATE TABLE staging_shippers CASCADE;
TRUNCATE TABLE staging_suppliers CASCADE;

-- =====================================================
-- LOAD DIMENSION SOURCE DATA
-- =====================================================

-- Load staging_customers from source Customers table
INSERT INTO staging_customers
SELECT * FROM Customers;

-- Verify load
SELECT 'staging_customers' AS table_name, COUNT(*) AS record_count
FROM staging_customers;

-- Load staging_employees from source Employees table
INSERT INTO staging_employees
SELECT * FROM Employees;

-- Verify load
SELECT 'staging_employees' AS table_name, COUNT(*) AS record_count
FROM staging_employees;

-- Load staging_categories from source Categories table
INSERT INTO staging_categories
SELECT * FROM Categories;

-- Verify load
SELECT 'staging_categories' AS table_name, COUNT(*) AS record_count
FROM staging_categories;

-- Load staging_suppliers from source Suppliers table
INSERT INTO staging_suppliers
SELECT * FROM Suppliers;

-- Verify load
SELECT 'staging_suppliers' AS table_name, COUNT(*) AS record_count
FROM staging_suppliers;

-- Load staging_products from source Products table
INSERT INTO staging_products
SELECT * FROM Products;

-- Verify load
SELECT 'staging_products' AS table_name, COUNT(*) AS record_count
FROM staging_products;

-- Load staging_shippers from source Shippers table
INSERT INTO staging_shippers
SELECT * FROM Shippers;

-- Verify load
SELECT 'staging_shippers' AS table_name, COUNT(*) AS record_count
FROM staging_shippers;

-- =====================================================
-- LOAD FACT SOURCE DATA
-- =====================================================

-- Load staging_orders from source Orders table
INSERT INTO staging_orders
SELECT * FROM Orders;

-- Verify load
SELECT 'staging_orders' AS table_name, COUNT(*) AS record_count
FROM staging_orders;

-- Load staging_order_details from source Order_Details table
INSERT INTO staging_order_details
SELECT * FROM Order_Details;

-- Verify load
SELECT 'staging_order_details' AS table_name, COUNT(*) AS record_count
FROM staging_order_details;

-- =====================================================
-- DATA QUALITY CHECKS
-- =====================================================

-- Check for NULL values in critical fields
SELECT
    'Orders with NULL CustomerID' AS check_description,
    COUNT(*) AS issue_count
FROM staging_orders
WHERE CustomerID IS NULL;

SELECT
    'Order Details with NULL ProductID' AS check_description,
    COUNT(*) AS issue_count
FROM staging_order_details
WHERE ProductID IS NULL;

SELECT
    'Orders with NULL OrderDate' AS check_description,
    COUNT(*) AS issue_count
FROM staging_orders
WHERE OrderDate IS NULL;

-- Check for orphaned records
SELECT
    'Order Details without matching Orders' AS check_description,
    COUNT(*) AS issue_count
FROM staging_order_details od
LEFT JOIN staging_orders o ON od.OrderID = o.OrderID
WHERE o.OrderID IS NULL;

SELECT
    'Orders without matching Customers' AS check_description,
    COUNT(*) AS issue_count
FROM staging_orders o
LEFT JOIN staging_customers c ON o.CustomerID = c.CustomerID
WHERE o.CustomerID IS NOT NULL AND c.CustomerID IS NULL;

-- Display summary of staging table loads
SELECT
    'STAGING DATA LOAD SUMMARY' AS summary_title,
    (SELECT COUNT(*) FROM staging_customers) AS customers,
    (SELECT COUNT(*) FROM staging_employees) AS employees,
    (SELECT COUNT(*) FROM staging_categories) AS categories,
    (SELECT COUNT(*) FROM staging_suppliers) AS suppliers,
    (SELECT COUNT(*) FROM staging_products) AS products,
    (SELECT COUNT(*) FROM staging_shippers) AS shippers,
    (SELECT COUNT(*) FROM staging_orders) AS orders,
    (SELECT COUNT(*) FROM staging_order_details) AS order_details;
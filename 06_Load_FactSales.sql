-- =====================================================
-- Script: 06_Load_FactSales.sql
-- Purpose: Load the FactSales fact table
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Loads transformed transactional data from
--              staging tables into FactSales with proper
--              foreign key relationships and calculations
-- =====================================================

-- Clear existing fact data
TRUNCATE TABLE FactSales CASCADE;

-- =====================================================
-- LOAD FactSales
-- =====================================================

INSERT INTO FactSales (
    DateID,
    CustomerID,
    ProductID,
    EmployeeID,
    CategoryID,
    ShipperID,
    SupplierID,
    QuantitySold,
    UnitPrice,
    Discount,
    TotalAmount,
    TaxAmount
)
SELECT
    d.DateID,
    c.CustomerID,
    p.ProductID,
    e.EmployeeID,
    cat.CategoryID,
    s.ShipperID,
    sup.SupplierID,
    od.Quantity AS QuantitySold,
    od.UnitPrice,
    od.Discount,
    -- Calculate TotalAmount: (Quantity * UnitPrice) - Discount
    -- Note: Discount is typically a percentage (0-1), so we calculate as:
    (od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalAmount,
    -- Calculate TaxAmount: 10% of TotalAmount
    (od.Quantity * od.UnitPrice * (1 - od.Discount) * 0.1) AS TaxAmount
FROM staging_order_details od
JOIN staging_orders o ON od.OrderID = o.OrderID
JOIN staging_customers c ON o.CustomerID = c.CustomerID
JOIN staging_products p ON od.ProductID = p.ProductID
LEFT JOIN staging_employees e ON o.EmployeeID = e.EmployeeID
LEFT JOIN staging_categories cat ON p.CategoryID = cat.CategoryID
LEFT JOIN staging_shippers s ON o.ShipVia = s.ShipperID
LEFT JOIN staging_suppliers sup ON p.SupplierID = sup.SupplierID
LEFT JOIN DimDate d ON o.OrderDate = d.Date
WHERE o.OrderDate IS NOT NULL;  -- Ensure we only load orders with valid dates

-- Verify FactSales load
SELECT
    'FactSales' AS fact_table,
    COUNT(*) AS total_records,
    MIN(TotalAmount) AS min_amount,
    MAX(TotalAmount) AS max_amount,
    AVG(TotalAmount) AS avg_amount,
    SUM(TotalAmount) AS total_sales
FROM FactSales;

-- =====================================================
-- DATA VALIDATION AND QUALITY CHECKS
-- =====================================================

-- Check for NULL foreign keys
SELECT
    'Sales with NULL DateID' AS check_description,
    COUNT(*) AS issue_count
FROM FactSales
WHERE DateID IS NULL;

SELECT
    'Sales with NULL CustomerID' AS check_description,
    COUNT(*) AS issue_count
FROM FactSales
WHERE CustomerID IS NULL;

SELECT
    'Sales with NULL ProductID' AS check_description,
    COUNT(*) AS issue_count
FROM FactSales
WHERE ProductID IS NULL;

-- Check referential integrity
SELECT
    'FactSales records' AS metric,
    COUNT(*) AS count
FROM FactSales
UNION ALL
SELECT
    'Unique Customers in Facts' AS metric,
    COUNT(DISTINCT CustomerID) AS count
FROM FactSales
UNION ALL
SELECT
    'Unique Products in Facts' AS metric,
    COUNT(DISTINCT ProductID) AS count
FROM FactSales
UNION ALL
SELECT
    'Unique Employees in Facts' AS metric,
    COUNT(DISTINCT EmployeeID) AS count
FROM FactSales
UNION ALL
SELECT
    'Unique Categories in Facts' AS metric,
    COUNT(DISTINCT CategoryID) AS count
FROM FactSales;

-- Verify total amounts match between staging and fact
SELECT
    'Source Data Total' AS source,
    SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS total_amount
FROM staging_order_details od
JOIN staging_orders o ON od.OrderID = o.OrderID
WHERE o.OrderDate IS NOT NULL
UNION ALL
SELECT
    'FactSales Total' AS source,
    SUM(TotalAmount) AS total_amount
FROM FactSales;

-- Display sample records
SELECT
    fs.SalesID,
    d.Date AS OrderDate,
    c.CompanyName AS Customer,
    p.ProductName AS Product,
    cat.CategoryName AS Category,
    fs.QuantitySold,
    fs.UnitPrice,
    fs.Discount,
    fs.TotalAmount,
    fs.TaxAmount
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
JOIN DimProduct p ON fs.ProductID = p.ProductID
LEFT JOIN DimCategory cat ON fs.CategoryID = cat.CategoryID
ORDER BY fs.SalesID
LIMIT 20;

-- =====================================================
-- SUMMARY STATISTICS
-- =====================================================

SELECT
    'FACT TABLE LOAD SUMMARY' AS summary_title,
    COUNT(*) AS total_sales_records,
    COUNT(DISTINCT DateID) AS unique_dates,
    COUNT(DISTINCT CustomerID) AS unique_customers,
    COUNT(DISTINCT ProductID) AS unique_products,
    COUNT(DISTINCT CategoryID) AS unique_categories,
    ROUND(SUM(TotalAmount)::NUMERIC, 2) AS total_revenue,
    ROUND(AVG(TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
    SUM(QuantitySold) AS total_units_sold
FROM FactSales;
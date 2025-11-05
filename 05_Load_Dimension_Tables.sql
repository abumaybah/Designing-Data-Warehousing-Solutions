-- =====================================================
-- Script: 05_Load_Dimension_Tables.sql
-- Purpose: Transform and load dimension tables
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Loads data from staging tables into
--              dimension tables with transformations
-- =====================================================

-- Clear existing dimension data
TRUNCATE TABLE DimCustomer CASCADE;
TRUNCATE TABLE DimEmployee CASCADE;
TRUNCATE TABLE DimCategory CASCADE;
TRUNCATE TABLE DimSupplier CASCADE;
TRUNCATE TABLE DimProduct CASCADE;
TRUNCATE TABLE DimShipper CASCADE;

-- =====================================================
-- LOAD DimCustomer
-- =====================================================

INSERT INTO DimCustomer (
    CustomerID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone
)
SELECT
    CustomerID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone
FROM staging_customers;

-- Verify load
SELECT 'DimCustomer' AS dimension, COUNT(*) AS record_count
FROM DimCustomer;

-- =====================================================
-- LOAD DimEmployee
-- =====================================================

INSERT INTO DimEmployee (
    EmployeeID,
    LastName,
    FirstName,
    Title,
    BirthDate,
    HireDate,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    HomePhone,
    Extension
)
SELECT
    EmployeeID,
    LastName,
    FirstName,
    Title,
    BirthDate,
    HireDate,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    HomePhone,
    Extension
FROM staging_employees;

-- Verify load
SELECT 'DimEmployee' AS dimension, COUNT(*) AS record_count
FROM DimEmployee;

-- =====================================================
-- LOAD DimCategory
-- =====================================================

INSERT INTO DimCategory (
    CategoryID,
    CategoryName,
    Description
)
SELECT
    CategoryID,
    CategoryName,
    Description
FROM staging_categories;

-- Verify load
SELECT 'DimCategory' AS dimension, COUNT(*) AS record_count
FROM DimCategory;

-- =====================================================
-- LOAD DimSupplier
-- =====================================================

INSERT INTO DimSupplier (
    SupplierID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone
)
SELECT
    SupplierID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone
FROM staging_suppliers;

-- Verify load
SELECT 'DimSupplier' AS dimension, COUNT(*) AS record_count
FROM DimSupplier;

-- =====================================================
-- LOAD DimProduct
-- =====================================================

INSERT INTO DimProduct (
    ProductID,
    ProductName,
    SupplierID,
    CategoryID,
    QuantityPerUnit,
    UnitPrice,
    UnitsInStock
)
SELECT
    ProductID,
    ProductName,
    SupplierID,
    CategoryID,
    QuantityPerUnit,
    UnitPrice,
    UnitsInStock
FROM staging_products;

-- Verify load
SELECT 'DimProduct' AS dimension, COUNT(*) AS record_count
FROM DimProduct;

-- =====================================================
-- LOAD DimShipper
-- =====================================================

INSERT INTO DimShipper (
    ShipperID,
    CompanyName,
    Phone
)
SELECT
    ShipperID,
    CompanyName,
    Phone
FROM staging_shippers;

-- Verify load
SELECT 'DimShipper' AS dimension, COUNT(*) AS record_count
FROM DimShipper;

-- =====================================================
-- DIMENSION LOAD SUMMARY
-- =====================================================

SELECT
    'DIMENSION LOAD SUMMARY' AS summary_title,
    (SELECT COUNT(*) FROM DimCustomer) AS customers,
    (SELECT COUNT(*) FROM DimEmployee) AS employees,
    (SELECT COUNT(*) FROM DimCategory) AS categories,
    (SELECT COUNT(*) FROM DimSupplier) AS suppliers,
    (SELECT COUNT(*) FROM DimProduct) AS products,
    (SELECT COUNT(*) FROM DimShipper) AS shippers,
    (SELECT COUNT(*) FROM DimDate) AS dates;

-- =====================================================
-- DATA QUALITY CHECKS
-- =====================================================

-- Check for products without categories
SELECT
    'Products without Categories' AS check_description,
    COUNT(*) AS issue_count
FROM DimProduct p
LEFT JOIN DimCategory c ON p.CategoryID = c.CategoryID
WHERE p.CategoryID IS NOT NULL AND c.CategoryID IS NULL;

-- Check for products without suppliers
SELECT
    'Products without Suppliers' AS check_description,
    COUNT(*) AS issue_count
FROM DimProduct p
LEFT JOIN DimSupplier s ON p.SupplierID = s.SupplierID
WHERE p.SupplierID IS NOT NULL AND s.SupplierID IS NULL;
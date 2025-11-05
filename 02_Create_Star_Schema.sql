-- =====================================================
-- Script: 02_Create_Star_Schema.sql
-- Purpose: Create dimension and fact tables for DWH
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Creates star schema with dimension tables
--              and FactSales fact table
-- =====================================================

-- Drop existing tables if they exist
DROP TABLE IF EXISTS FactSales CASCADE;
DROP TABLE IF EXISTS DimDate CASCADE;
DROP TABLE IF EXISTS DimCustomer CASCADE;
DROP TABLE IF EXISTS DimProduct CASCADE;
DROP TABLE IF EXISTS DimEmployee CASCADE;
DROP TABLE IF EXISTS DimCategory CASCADE;
DROP TABLE IF EXISTS DimShipper CASCADE;
DROP TABLE IF EXISTS DimSupplier CASCADE;

-- =====================================================
-- DIMENSION TABLES
-- =====================================================

-- Create DimDate dimension table
CREATE TABLE DimDate (
    DateID INTEGER PRIMARY KEY,
    Date DATE NOT NULL UNIQUE,
    Day INTEGER NOT NULL,
    Month INTEGER NOT NULL,
    Year INTEGER NOT NULL,
    Quarter INTEGER NOT NULL,
    WeekOfYear INTEGER NOT NULL,
    MonthName VARCHAR(10),
    DayOfWeek INTEGER,
    DayName VARCHAR(10)
);

-- Create DimCustomer dimension table
CREATE TABLE DimCustomer (
    CustomerID VARCHAR(5) PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    ContactName VARCHAR(30),
    ContactTitle VARCHAR(30),
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    Phone VARCHAR(24)
);

-- Create DimProduct dimension table
CREATE TABLE DimProduct (
    ProductID INTEGER PRIMARY KEY,
    ProductName VARCHAR(40) NOT NULL,
    SupplierID INTEGER,
    CategoryID INTEGER,
    QuantityPerUnit VARCHAR(20),
    UnitPrice DECIMAL(10,2),
    UnitsInStock SMALLINT
);

-- Create DimEmployee dimension table
CREATE TABLE DimEmployee (
    EmployeeID INTEGER PRIMARY KEY,
    LastName VARCHAR(20) NOT NULL,
    FirstName VARCHAR(10) NOT NULL,
    Title VARCHAR(30),
    BirthDate DATE,
    HireDate DATE,
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    HomePhone VARCHAR(24),
    Extension VARCHAR(4)
);

-- Create DimCategory dimension table
CREATE TABLE DimCategory (
    CategoryID INTEGER PRIMARY KEY,
    CategoryName VARCHAR(15) NOT NULL,
    Description TEXT
);

-- Create DimShipper dimension table
CREATE TABLE DimShipper (
    ShipperID INTEGER PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    Phone VARCHAR(24)
);

-- Create DimSupplier dimension table
CREATE TABLE DimSupplier (
    SupplierID INTEGER PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    ContactName VARCHAR(30),
    ContactTitle VARCHAR(30),
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    Phone VARCHAR(24)
);

-- =====================================================
-- FACT TABLE
-- =====================================================

-- Create FactSales fact table
CREATE TABLE FactSales (
    SalesID SERIAL PRIMARY KEY,
    DateID INTEGER,
    CustomerID VARCHAR(5),
    ProductID INTEGER,
    EmployeeID INTEGER,
    CategoryID INTEGER,
    ShipperID INTEGER,
    SupplierID INTEGER,
    QuantitySold SMALLINT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    Discount REAL NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(12,2),
    TaxAmount DECIMAL(12,2),

    -- Foreign key constraints
    CONSTRAINT fk_factsales_date FOREIGN KEY (DateID)
        REFERENCES DimDate(DateID),
    CONSTRAINT fk_factsales_customer FOREIGN KEY (CustomerID)
        REFERENCES DimCustomer(CustomerID),
    CONSTRAINT fk_factsales_product FOREIGN KEY (ProductID)
        REFERENCES DimProduct(ProductID),
    CONSTRAINT fk_factsales_employee FOREIGN KEY (EmployeeID)
        REFERENCES DimEmployee(EmployeeID),
    CONSTRAINT fk_factsales_category FOREIGN KEY (CategoryID)
        REFERENCES DimCategory(CategoryID),
    CONSTRAINT fk_factsales_shipper FOREIGN KEY (ShipperID)
        REFERENCES DimShipper(ShipperID),
    CONSTRAINT fk_factsales_supplier FOREIGN KEY (SupplierID)
        REFERENCES DimSupplier(SupplierID)
);

-- =====================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =====================================================

-- Indexes on DimDate
CREATE INDEX idx_dimdate_date ON DimDate(Date);
CREATE INDEX idx_dimdate_year_month ON DimDate(Year, Month);
CREATE INDEX idx_dimdate_quarter ON DimDate(Quarter);

-- Indexes on DimCustomer
CREATE INDEX idx_dimcustomer_country ON DimCustomer(Country);
CREATE INDEX idx_dimcustomer_city ON DimCustomer(City);

-- Indexes on DimProduct
CREATE INDEX idx_dimproduct_categoryid ON DimProduct(CategoryID);
CREATE INDEX idx_dimproduct_supplierid ON DimProduct(SupplierID);

-- Indexes on FactSales for query optimization
CREATE INDEX idx_factsales_dateid ON FactSales(DateID);
CREATE INDEX idx_factsales_customerid ON FactSales(CustomerID);
CREATE INDEX idx_factsales_productid ON FactSales(ProductID);
CREATE INDEX idx_factsales_employeeid ON FactSales(EmployeeID);
CREATE INDEX idx_factsales_categoryid ON FactSales(CategoryID);
CREATE INDEX idx_factsales_shipperid ON FactSales(ShipperID);
CREATE INDEX idx_factsales_supplierid ON FactSales(SupplierID);

-- Composite indexes for common query patterns
CREATE INDEX idx_factsales_date_category ON FactSales(DateID, CategoryID);
CREATE INDEX idx_factsales_date_product ON FactSales(DateID, ProductID);
CREATE INDEX idx_factsales_date_customer ON FactSales(DateID, CustomerID);

-- =====================================================
-- TABLE COMMENTS
-- =====================================================

COMMENT ON TABLE DimDate IS 'Date dimension table with calendar attributes';
COMMENT ON TABLE DimCustomer IS 'Customer dimension table';
COMMENT ON TABLE DimProduct IS 'Product dimension table';
COMMENT ON TABLE DimEmployee IS 'Employee dimension table';
COMMENT ON TABLE DimCategory IS 'Product category dimension table';
COMMENT ON TABLE DimShipper IS 'Shipping company dimension table';
COMMENT ON TABLE DimSupplier IS 'Supplier dimension table';
COMMENT ON TABLE FactSales IS 'Sales fact table containing transactional sales data';
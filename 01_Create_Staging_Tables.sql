-- =====================================================
-- Script: 01_Create_Staging_Tables.sql
-- Purpose: Create staging tables for ETL process
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Creates staging tables that mirror the
--              source tables from Northwind database
-- =====================================================

-- Drop existing staging tables if they exist
DROP TABLE IF EXISTS staging_order_details CASCADE;
DROP TABLE IF EXISTS staging_orders CASCADE;
DROP TABLE IF EXISTS staging_products CASCADE;
DROP TABLE IF EXISTS staging_customers CASCADE;
DROP TABLE IF EXISTS staging_employees CASCADE;
DROP TABLE IF EXISTS staging_categories CASCADE;
DROP TABLE IF EXISTS staging_shippers CASCADE;
DROP TABLE IF EXISTS staging_suppliers CASCADE;

-- Create staging_customers table
CREATE TABLE staging_customers (
    CustomerID VARCHAR(5) PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    ContactName VARCHAR(30),
    ContactTitle VARCHAR(30),
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    Phone VARCHAR(24),
    Fax VARCHAR(24)
);

-- Create staging_employees table
CREATE TABLE staging_employees (
    EmployeeID SERIAL PRIMARY KEY,
    LastName VARCHAR(20) NOT NULL,
    FirstName VARCHAR(10) NOT NULL,
    Title VARCHAR(30),
    TitleOfCourtesy VARCHAR(25),
    BirthDate DATE,
    HireDate DATE,
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    HomePhone VARCHAR(24),
    Extension VARCHAR(4),
    Photo BYTEA,
    Notes TEXT,
    ReportsTo INTEGER,
    PhotoPath VARCHAR(255)
);

-- Create staging_categories table
CREATE TABLE staging_categories (
    CategoryID SERIAL PRIMARY KEY,
    CategoryName VARCHAR(15) NOT NULL,
    Description TEXT,
    Picture BYTEA
);

-- Create staging_suppliers table
CREATE TABLE staging_suppliers (
    SupplierID SERIAL PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    ContactName VARCHAR(30),
    ContactTitle VARCHAR(30),
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    Phone VARCHAR(24),
    Fax VARCHAR(24),
    HomePage TEXT
);

-- Create staging_products table
CREATE TABLE staging_products (
    ProductID SERIAL PRIMARY KEY,
    ProductName VARCHAR(40) NOT NULL,
    SupplierID INTEGER,
    CategoryID INTEGER,
    QuantityPerUnit VARCHAR(20),
    UnitPrice DECIMAL(10,2),
    UnitsInStock SMALLINT,
    UnitsOnOrder SMALLINT,
    ReorderLevel SMALLINT,
    Discontinued BOOLEAN NOT NULL DEFAULT FALSE
);

-- Create staging_shippers table
CREATE TABLE staging_shippers (
    ShipperID SERIAL PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    Phone VARCHAR(24)
);

-- Create staging_orders table
CREATE TABLE staging_orders (
    OrderID SERIAL PRIMARY KEY,
    CustomerID VARCHAR(5),
    EmployeeID INTEGER,
    OrderDate DATE,
    RequiredDate DATE,
    ShippedDate DATE,
    ShipVia INTEGER,
    Freight DECIMAL(10,2),
    ShipName VARCHAR(40),
    ShipAddress VARCHAR(60),
    ShipCity VARCHAR(15),
    ShipRegion VARCHAR(15),
    ShipPostalCode VARCHAR(10),
    ShipCountry VARCHAR(15)
);

-- Create staging_order_details table
CREATE TABLE staging_order_details (
    OrderID INTEGER NOT NULL,
    ProductID INTEGER NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    Quantity SMALLINT NOT NULL,
    Discount REAL NOT NULL,
    PRIMARY KEY (OrderID, ProductID)
);

-- Create indexes on staging tables for better performance
CREATE INDEX idx_staging_orders_customerid ON staging_orders(CustomerID);
CREATE INDEX idx_staging_orders_employeeid ON staging_orders(EmployeeID);
CREATE INDEX idx_staging_orders_orderdate ON staging_orders(OrderDate);
CREATE INDEX idx_staging_order_details_orderid ON staging_order_details(OrderID);
CREATE INDEX idx_staging_order_details_productid ON staging_order_details(ProductID);
CREATE INDEX idx_staging_products_categoryid ON staging_products(CategoryID);
CREATE INDEX idx_staging_products_supplierid ON staging_products(SupplierID);

COMMENT ON TABLE staging_customers IS 'Staging table for customer data from Northwind';
COMMENT ON TABLE staging_employees IS 'Staging table for employee data from Northwind';
COMMENT ON TABLE staging_categories IS 'Staging table for category data from Northwind';
COMMENT ON TABLE staging_suppliers IS 'Staging table for supplier data from Northwind';
COMMENT ON TABLE staging_products IS 'Staging table for product data from Northwind';
COMMENT ON TABLE staging_shippers IS 'Staging table for shipper data from Northwind';
COMMENT ON TABLE staging_orders IS 'Staging table for order data from Northwind';
COMMENT ON TABLE staging_order_details IS 'Staging table for order details data from Northwind';
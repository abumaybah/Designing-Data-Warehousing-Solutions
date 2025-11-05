-- =====================================================
-- Script: 09_Report_Top_Customers.sql
-- Purpose: Top Five Customers by Transactions and Purchases
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display top 5 customers by number of
--              transactions and total purchase amount
-- =====================================================

-- Top 5 Customers by Number of Transactions
SELECT
    c.CustomerID,
    c.CompanyName,
    c.ContactName,
    c.Country,
    c.City,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_items_purchased,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_purchase_amount,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax_paid
FROM FactSales fs
JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CompanyName,
    c.ContactName,
    c.Country,
    c.City
ORDER BY transaction_count DESC
LIMIT 5;

-- =====================================================
-- Top 5 Customers by Total Purchase Amount
-- =====================================================

SELECT
    c.CustomerID,
    c.CompanyName,
    c.ContactName,
    c.Country,
    c.City,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_items_purchased,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_purchase_amount,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax_paid
FROM FactSales fs
JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CompanyName,
    c.ContactName,
    c.Country,
    c.City
ORDER BY total_purchase_amount DESC
LIMIT 5;

-- =====================================================
-- Combined Top 5 Customers Report
-- =====================================================

-- Shows customers who rank in top 5 by either metric
WITH customer_metrics AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.ContactName,
        c.Country,
        c.City,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS total_items_purchased,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_purchase_amount,
        ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
        ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax_paid,
        ROW_NUMBER() OVER (ORDER BY COUNT(fs.SalesID) DESC) AS rank_by_transactions,
        ROW_NUMBER() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS rank_by_amount
    FROM FactSales fs
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        c.CustomerID,
        c.CompanyName,
        c.ContactName,
        c.Country,
        c.City
)
SELECT
    CustomerID,
    CompanyName,
    ContactName,
    Country,
    City,
    transaction_count,
    total_items_purchased,
    total_purchase_amount,
    avg_transaction_value,
    total_tax_paid,
    rank_by_transactions,
    rank_by_amount
FROM customer_metrics
WHERE rank_by_transactions <= 5
   OR rank_by_amount <= 5
ORDER BY rank_by_amount;

-- =====================================================
-- Customer Loyalty Analysis (Top 5 by Consistency)
-- =====================================================

-- Identifies top customers based on purchase frequency and value
WITH customer_analysis AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.ContactName,
        c.Country,
        COUNT(DISTINCT d.DateID) AS days_with_purchases,
        COUNT(fs.SalesID) AS transaction_count,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_purchase_amount,
        ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
        MIN(d.Date) AS first_purchase_date,
        MAX(d.Date) AS last_purchase_date
    FROM FactSales fs
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    JOIN DimDate d ON fs.DateID = d.DateID
    GROUP BY
        c.CustomerID,
        c.CompanyName,
        c.ContactName,
        c.Country
)
SELECT
    CustomerID,
    CompanyName,
    ContactName,
    Country,
    transaction_count,
    total_purchase_amount,
    avg_transaction_value,
    days_with_purchases,
    first_purchase_date,
    last_purchase_date,
    (last_purchase_date - first_purchase_date) AS customer_lifespan_days,
    ROUND(
        total_purchase_amount / NULLIF((last_purchase_date - first_purchase_date + 1), 0),
        2
    ) AS avg_daily_spending
FROM customer_analysis
ORDER BY total_purchase_amount DESC
LIMIT 5;

-- =====================================================
-- Top 5 Customers by Country
-- =====================================================

-- Shows top customer in each country
WITH ranked_customers AS (
    SELECT
        c.CustomerID,
        c.CompanyName,
        c.Country,
        c.City,
        COUNT(fs.SalesID) AS transaction_count,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_purchase_amount,
        ROW_NUMBER() OVER (PARTITION BY c.Country ORDER BY SUM(fs.TotalAmount) DESC) AS country_rank
    FROM FactSales fs
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        c.CustomerID,
        c.CompanyName,
        c.Country,
        c.City
)
SELECT
    Country,
    CustomerID,
    CompanyName,
    City,
    transaction_count,
    total_purchase_amount,
    country_rank
FROM ranked_customers
WHERE country_rank = 1
ORDER BY total_purchase_amount DESC
LIMIT 5;
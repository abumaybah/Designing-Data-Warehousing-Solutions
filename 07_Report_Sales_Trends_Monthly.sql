-- =====================================================
-- Script: 07_Report_Sales_Trends_Monthly.sql
-- Purpose: Sales trends per product category monthly
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display average sales amount, quantities
--              sold, and transaction counts grouped by
--              month and product category for Jan, Feb, Mar
-- =====================================================

-- Sales Trends per Product Category Monthly
-- This query analyzes sales patterns for the first quarter
SELECT
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_sales_amount,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales_amount,
    ROUND(AVG(fs.QuantitySold)::NUMERIC, 2) AS avg_quantity_per_transaction
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
WHERE d.Month IN (1, 2, 3)  -- January, February, March
GROUP BY
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName
ORDER BY
    d.Year,
    d.Month,
    cat.CategoryName;

-- =====================================================
-- ALTERNATIVE VIEW: Pivot-style comparison
-- =====================================================

-- This provides a comparative view across the three months
SELECT
    cat.CategoryName,
    -- January metrics
    SUM(CASE WHEN d.Month = 1 THEN fs.TotalAmount ELSE 0 END) AS jan_sales,
    COUNT(CASE WHEN d.Month = 1 THEN fs.SalesID END) AS jan_transactions,
    SUM(CASE WHEN d.Month = 1 THEN fs.QuantitySold ELSE 0 END) AS jan_quantity,
    -- February metrics
    SUM(CASE WHEN d.Month = 2 THEN fs.TotalAmount ELSE 0 END) AS feb_sales,
    COUNT(CASE WHEN d.Month = 2 THEN fs.SalesID END) AS feb_transactions,
    SUM(CASE WHEN d.Month = 2 THEN fs.QuantitySold ELSE 0 END) AS feb_quantity,
    -- March metrics
    SUM(CASE WHEN d.Month = 3 THEN fs.TotalAmount ELSE 0 END) AS mar_sales,
    COUNT(CASE WHEN d.Month = 3 THEN fs.SalesID END) AS mar_transactions,
    SUM(CASE WHEN d.Month = 3 THEN fs.QuantitySold ELSE 0 END) AS mar_quantity,
    -- Overall metrics
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
WHERE d.Month IN (1, 2, 3)
GROUP BY cat.CategoryName
ORDER BY
    (SUM(CASE WHEN d.Month = 1 THEN fs.TotalAmount ELSE 0 END) +
     SUM(CASE WHEN d.Month = 2 THEN fs.TotalAmount ELSE 0 END) +
     SUM(CASE WHEN d.Month = 3 THEN fs.TotalAmount ELSE 0 END)) DESC;

-- =====================================================
-- TREND ANALYSIS: Month-over-month growth
-- =====================================================

WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS total_sales,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS quantity_sold
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    WHERE d.Month IN (1, 2, 3)
    GROUP BY d.Year, d.Month, d.MonthName, cat.CategoryName
)
SELECT
    Year,
    Month,
    MonthName,
    CategoryName,
    ROUND(total_sales::NUMERIC, 2) AS total_sales,
    transaction_count,
    quantity_sold,
    ROUND(
        (total_sales - LAG(total_sales) OVER (PARTITION BY CategoryName ORDER BY Year, Month)) /
        NULLIF(LAG(total_sales) OVER (PARTITION BY CategoryName ORDER BY Year, Month), 0) * 100
    , 2) AS sales_growth_percent
FROM monthly_sales
ORDER BY CategoryName, Year, Month;
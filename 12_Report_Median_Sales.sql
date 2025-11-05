-- =====================================================
-- Script: 12_Report_Median_Sales.sql
-- Purpose: Median Sales Value by Category and Country
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display median monthly sales value by
--              product category and customer country
--              using PERCENTILE_CONT function
-- =====================================================

-- Median Monthly Sales by Category and Country
-- Step 1: Aggregate monthly sales first
WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country,
        SUM(fs.TotalAmount) AS monthly_sales_value
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country
)
-- Step 2: Calculate median using PERCENTILE_CONT
SELECT
    CategoryName,
    Country,
    COUNT(*) AS month_count,
    ROUND(MIN(monthly_sales_value)::NUMERIC, 2) AS min_monthly_sales,
    ROUND(MAX(monthly_sales_value)::NUMERIC, 2) AS max_monthly_sales,
    ROUND(AVG(monthly_sales_value)::NUMERIC, 2) AS avg_monthly_sales,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS median_monthly_sales
FROM monthly_sales
GROUP BY
    CategoryName,
    Country
HAVING COUNT(*) >= 2  -- Only include combinations with at least 2 months of data
ORDER BY
    CategoryName,
    median_monthly_sales DESC;

-- =====================================================
-- Median Sales with Quartile Analysis
-- =====================================================

WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country,
        SUM(fs.TotalAmount) AS monthly_sales_value,
        COUNT(fs.SalesID) AS transaction_count
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country
)
SELECT
    CategoryName,
    Country,
    COUNT(*) AS month_count,
    SUM(transaction_count) AS total_transactions,
    ROUND(
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS first_quartile,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS median_monthly_sales,
    ROUND(
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS third_quartile,
    ROUND(AVG(monthly_sales_value)::NUMERIC, 2) AS avg_monthly_sales,
    ROUND(STDDEV(monthly_sales_value)::NUMERIC, 2) AS std_dev
FROM monthly_sales
GROUP BY
    CategoryName,
    Country
HAVING COUNT(*) >= 3
ORDER BY
    median_monthly_sales DESC;

-- =====================================================
-- Top 10 Category-Country Combinations by Median Sales
-- =====================================================

WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country,
        SUM(fs.TotalAmount) AS monthly_sales_value
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country
),
median_calculations AS (
    SELECT
        CategoryName,
        Country,
        COUNT(*) AS month_count,
        ROUND(
            PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
            2
        ) AS median_monthly_sales,
        ROUND(AVG(monthly_sales_value)::NUMERIC, 2) AS avg_monthly_sales
    FROM monthly_sales
    GROUP BY
        CategoryName,
        Country
    HAVING COUNT(*) >= 2
)
SELECT
    CategoryName,
    Country,
    month_count,
    median_monthly_sales,
    avg_monthly_sales,
    ROUND((median_monthly_sales - avg_monthly_sales)::NUMERIC, 2) AS median_vs_avg_difference
FROM median_calculations
ORDER BY median_monthly_sales DESC
LIMIT 10;

-- =====================================================
-- Category Analysis: Median by Country
-- =====================================================

-- Shows median sales for each category across different countries
WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country,
        SUM(fs.TotalAmount) AS monthly_sales_value
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country
)
SELECT
    CategoryName,
    COUNT(DISTINCT Country) AS countries_served,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS overall_median_monthly_sales,
    ROUND(AVG(monthly_sales_value)::NUMERIC, 2) AS overall_avg_monthly_sales,
    ROUND(MIN(monthly_sales_value)::NUMERIC, 2) AS min_monthly_sales,
    ROUND(MAX(monthly_sales_value)::NUMERIC, 2) AS max_monthly_sales
FROM monthly_sales
GROUP BY CategoryName
ORDER BY overall_median_monthly_sales DESC;

-- =====================================================
-- Country Analysis: Median by Category
-- =====================================================

-- Shows median sales for each country across different categories
WITH monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country,
        SUM(fs.TotalAmount) AS monthly_sales_value
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    JOIN DimCustomer c ON fs.CustomerID = c.CustomerID
    GROUP BY
        d.Year,
        d.Month,
        cat.CategoryName,
        c.Country
)
SELECT
    Country,
    COUNT(DISTINCT CategoryName) AS categories_purchased,
    COUNT(*) AS total_month_category_combinations,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_sales_value)::NUMERIC,
        2
    ) AS median_monthly_sales,
    ROUND(AVG(monthly_sales_value)::NUMERIC, 2) AS avg_monthly_sales,
    ROUND(SUM(monthly_sales_value)::NUMERIC, 2) AS total_sales
FROM monthly_sales
GROUP BY Country
ORDER BY median_monthly_sales DESC;
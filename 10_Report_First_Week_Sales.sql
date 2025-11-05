-- =====================================================
-- Script: 10_Report_First_Week_Sales.sql
-- Purpose: Sales Chart for First Week of Each Month
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display sales chart showing total amount
--              and quantity sold for the first week of
--              each month
-- =====================================================

-- Sales for First Week (Days 1-7) of Each Month
SELECT
    d.Year,
    d.Month,
    d.MonthName,
    d.Day,
    d.Date,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales_amount,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
WHERE d.Day BETWEEN 1 AND 7  -- First week of the month
GROUP BY
    d.Year,
    d.Month,
    d.MonthName,
    d.Day,
    d.Date
ORDER BY
    d.Year,
    d.Month,
    d.Day;

-- =====================================================
-- Summary by Month (First Week Aggregated)
-- =====================================================

SELECT
    d.Year,
    d.Month,
    d.MonthName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales_amount,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
    COUNT(DISTINCT fs.CustomerID) AS unique_customers,
    COUNT(DISTINCT fs.ProductID) AS unique_products
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
WHERE d.Day BETWEEN 1 AND 7  -- First week of the month
GROUP BY
    d.Year,
    d.Month,
    d.MonthName
ORDER BY
    d.Year,
    d.Month;

-- =====================================================
-- Day-by-Day Comparison Across Months
-- =====================================================

-- Pivot view showing each day of first week across different months
SELECT
    d.Day,
    d.DayName,
    COUNT(DISTINCT CASE WHEN d.Month = 1 THEN fs.SalesID END) AS jan_transactions,
    ROUND(SUM(CASE WHEN d.Month = 1 THEN fs.TotalAmount ELSE 0 END)::NUMERIC, 2) AS jan_sales,
    SUM(CASE WHEN d.Month = 1 THEN fs.QuantitySold ELSE 0 END) AS jan_quantity,

    COUNT(DISTINCT CASE WHEN d.Month = 2 THEN fs.SalesID END) AS feb_transactions,
    ROUND(SUM(CASE WHEN d.Month = 2 THEN fs.TotalAmount ELSE 0 END)::NUMERIC, 2) AS feb_sales,
    SUM(CASE WHEN d.Month = 2 THEN fs.QuantitySold ELSE 0 END) AS feb_quantity,

    COUNT(DISTINCT CASE WHEN d.Month = 3 THEN fs.SalesID END) AS mar_transactions,
    ROUND(SUM(CASE WHEN d.Month = 3 THEN fs.TotalAmount ELSE 0 END)::NUMERIC, 2) AS mar_sales,
    SUM(CASE WHEN d.Month = 3 THEN fs.QuantitySold ELSE 0 END) AS mar_quantity
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
WHERE d.Day BETWEEN 1 AND 7
  AND d.Month IN (1, 2, 3)
GROUP BY
    d.Day,
    d.DayName
ORDER BY d.Day;

-- =====================================================
-- First Week Performance vs Monthly Average
-- =====================================================

WITH first_week_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        SUM(fs.TotalAmount) AS first_week_total,
        SUM(fs.QuantitySold) AS first_week_quantity,
        COUNT(fs.SalesID) AS first_week_transactions
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    WHERE d.Day BETWEEN 1 AND 7
    GROUP BY d.Year, d.Month, d.MonthName
),
monthly_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        SUM(fs.TotalAmount) AS monthly_total,
        SUM(fs.QuantitySold) AS monthly_quantity,
        COUNT(fs.SalesID) AS monthly_transactions,
        COUNT(DISTINCT d.Day) AS days_in_month
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    GROUP BY d.Year, d.Month, d.MonthName
)
SELECT
    fw.Year,
    fw.Month,
    fw.MonthName,
    ROUND(fw.first_week_total::NUMERIC, 2) AS first_week_sales,
    fw.first_week_quantity,
    fw.first_week_transactions,
    ROUND(ms.monthly_total::NUMERIC, 2) AS monthly_total_sales,
    ms.monthly_quantity AS monthly_quantity,
    ms.monthly_transactions,
    ROUND((fw.first_week_total / NULLIF(ms.monthly_total, 0) * 100)::NUMERIC, 2) AS first_week_pct_of_month,
    ROUND((fw.first_week_total / 7)::NUMERIC, 2) AS first_week_daily_avg,
    ROUND((ms.monthly_total / NULLIF(ms.days_in_month, 0))::NUMERIC, 2) AS monthly_daily_avg
FROM first_week_sales fw
JOIN monthly_sales ms ON fw.Year = ms.Year AND fw.Month = ms.Month
ORDER BY fw.Year, fw.Month;

-- =====================================================
-- Category Performance in First Week
-- =====================================================

SELECT
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
WHERE d.Day BETWEEN 1 AND 7
GROUP BY
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName
ORDER BY
    d.Year,
    d.Month,
    total_sales DESC;
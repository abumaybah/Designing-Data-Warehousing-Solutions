-- =====================================================
-- Script: 11_Report_Weekly_Sales_Categories.sql
-- Purpose: Weekly Sales Report by Product Categories
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display weekly sales report with monthly
--              totals by product category for one year
-- =====================================================

-- Weekly Sales by Product Category with Monthly Totals
SELECT
    d.Year,
    d.Month,
    d.MonthName,
    d.WeekOfYear,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS weekly_sales_amount,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    d.Year,
    d.Month,
    d.MonthName,
    d.WeekOfYear,
    cat.CategoryName
ORDER BY
    d.Year,
    d.Month,
    d.WeekOfYear,
    cat.CategoryName;

-- =====================================================
-- Weekly Sales with Rolling Monthly Totals
-- =====================================================

WITH weekly_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        d.WeekOfYear,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS weekly_amount,
        SUM(fs.QuantitySold) AS weekly_quantity,
        COUNT(fs.SalesID) AS weekly_transactions
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName,
        d.WeekOfYear,
        cat.CategoryName
),
monthly_totals AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS monthly_amount,
        SUM(fs.QuantitySold) AS monthly_quantity,
        COUNT(fs.SalesID) AS monthly_transactions
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName,
        cat.CategoryName
)
SELECT
    ws.Year,
    ws.Month,
    ws.MonthName,
    ws.WeekOfYear,
    ws.CategoryName,
    ROUND(ws.weekly_amount::NUMERIC, 2) AS weekly_sales,
    ws.weekly_quantity,
    ws.weekly_transactions,
    ROUND(mt.monthly_amount::NUMERIC, 2) AS monthly_total_sales,
    mt.monthly_quantity AS monthly_total_quantity,
    mt.monthly_transactions AS monthly_total_transactions,
    ROUND((ws.weekly_amount / NULLIF(mt.monthly_amount, 0) * 100)::NUMERIC, 2) AS pct_of_monthly_sales
FROM weekly_sales ws
JOIN monthly_totals mt
    ON ws.Year = mt.Year
    AND ws.Month = mt.Month
    AND ws.CategoryName = mt.CategoryName
ORDER BY
    ws.Year,
    ws.Month,
    ws.WeekOfYear,
    ws.CategoryName;

-- =====================================================
-- One Year Weekly Summary (Condensed View)
-- =====================================================

-- Shows one full year of weekly sales by category
SELECT
    d.Year,
    d.WeekOfYear,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS weekly_sales_amount
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
WHERE d.Year = (SELECT MAX(Year) FROM DimDate WHERE DateID IN (SELECT DateID FROM FactSales))
GROUP BY
    d.Year,
    d.WeekOfYear,
    cat.CategoryName
ORDER BY
    d.WeekOfYear,
    cat.CategoryName;

-- =====================================================
-- Pivot View: Weekly Sales Across Categories
-- =====================================================

-- Shows all categories side-by-side for each week
WITH weekly_category_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        d.WeekOfYear,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS sales_amount
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName,
        d.WeekOfYear,
        cat.CategoryName
)
SELECT
    Year,
    Month,
    MonthName,
    WeekOfYear,
    ROUND(SUM(CASE WHEN CategoryName = 'Beverages' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS beverages,
    ROUND(SUM(CASE WHEN CategoryName = 'Condiments' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS condiments,
    ROUND(SUM(CASE WHEN CategoryName = 'Confections' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS confections,
    ROUND(SUM(CASE WHEN CategoryName = 'Dairy Products' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS dairy_products,
    ROUND(SUM(CASE WHEN CategoryName = 'Grains/Cereals' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS grains_cereals,
    ROUND(SUM(CASE WHEN CategoryName = 'Meat/Poultry' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS meat_poultry,
    ROUND(SUM(CASE WHEN CategoryName = 'Produce' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS produce,
    ROUND(SUM(CASE WHEN CategoryName = 'Seafood' THEN sales_amount ELSE 0 END)::NUMERIC, 2) AS seafood,
    ROUND(SUM(sales_amount)::NUMERIC, 2) AS total_weekly_sales
FROM weekly_category_sales
GROUP BY
    Year,
    Month,
    MonthName,
    WeekOfYear
ORDER BY
    Year,
    Month,
    WeekOfYear;

-- =====================================================
-- Monthly Summary Totals by Category
-- =====================================================

SELECT
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName,
    COUNT(DISTINCT d.WeekOfYear) AS weeks_in_month,
    COUNT(fs.SalesID) AS total_transactions,
    SUM(fs.QuantitySold) AS total_quantity,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS monthly_total_sales,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimDate d ON fs.DateID = d.DateID
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    d.Year,
    d.Month,
    d.MonthName,
    cat.CategoryName
ORDER BY
    d.Year,
    d.Month,
    monthly_total_sales DESC;
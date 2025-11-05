-- =====================================================
-- Script: 08_Report_Top_Products.sql
-- Purpose: Top Products by Transactions and Sales Monthly
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display top 5 products by number of
--              transactions, total sales, and tax amount
--              with category information
-- =====================================================

-- Top 5 Products by Number of Transactions
SELECT
    p.ProductID,
    p.ProductName,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimProduct p ON fs.ProductID = p.ProductID
LEFT JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    p.ProductID,
    p.ProductName,
    cat.CategoryName
ORDER BY transaction_count DESC
LIMIT 5;

-- =====================================================
-- Top 5 Products by Total Sales Amount
-- =====================================================

SELECT
    p.ProductID,
    p.ProductName,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimProduct p ON fs.ProductID = p.ProductID
LEFT JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    p.ProductID,
    p.ProductName,
    cat.CategoryName
ORDER BY total_sales DESC
LIMIT 5;

-- =====================================================
-- Top 5 Products by Total Tax Amount
-- =====================================================

SELECT
    p.ProductID,
    p.ProductName,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
FROM FactSales fs
JOIN DimProduct p ON fs.ProductID = p.ProductID
LEFT JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    p.ProductID,
    p.ProductName,
    cat.CategoryName
ORDER BY total_tax DESC
LIMIT 5;

-- =====================================================
-- Monthly Top 5 Products Analysis
-- =====================================================

-- This shows top 5 products for each month
WITH monthly_product_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        p.ProductID,
        p.ProductName,
        cat.CategoryName,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS total_quantity_sold,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
        ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax,
        ROW_NUMBER() OVER (PARTITION BY d.Year, d.Month ORDER BY SUM(fs.TotalAmount) DESC) AS sales_rank
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    LEFT JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName,
        p.ProductID,
        p.ProductName,
        cat.CategoryName
)
SELECT
    Year,
    Month,
    MonthName,
    sales_rank AS rank,
    ProductName,
    CategoryName,
    transaction_count,
    total_quantity_sold,
    total_sales,
    total_tax
FROM monthly_product_sales
WHERE sales_rank <= 5
ORDER BY Year, Month, sales_rank;

-- =====================================================
-- Combined Top 5 Report with All Metrics
-- =====================================================

-- This provides a comprehensive view of top products
WITH product_metrics AS (
    SELECT
        p.ProductID,
        p.ProductName,
        cat.CategoryName,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS total_quantity_sold,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
        ROUND(SUM(fs.TaxAmount)::NUMERIC, 2) AS total_tax,
        ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
        ROW_NUMBER() OVER (ORDER BY COUNT(fs.SalesID) DESC) AS rank_by_transactions,
        ROW_NUMBER() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS rank_by_sales,
        ROW_NUMBER() OVER (ORDER BY SUM(fs.TaxAmount) DESC) AS rank_by_tax
    FROM FactSales fs
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    LEFT JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        p.ProductID,
        p.ProductName,
        cat.CategoryName
)
SELECT
    ProductID,
    ProductName,
    CategoryName,
    transaction_count,
    total_quantity_sold,
    total_sales,
    total_tax,
    avg_transaction_value,
    rank_by_transactions,
    rank_by_sales,
    rank_by_tax
FROM product_metrics
WHERE rank_by_transactions <= 5
   OR rank_by_sales <= 5
   OR rank_by_tax <= 5
ORDER BY rank_by_sales;
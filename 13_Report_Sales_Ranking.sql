-- =====================================================
-- Script: 13_Report_Sales_Ranking.sql
-- Purpose: Sales Ranking by Product Categories
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Display sales rankings by product category
--              with best-selling categories at the top
--              using RANK() window function
-- =====================================================

-- Overall Sales Ranking by Category
SELECT
    cat.CategoryID,
    cat.CategoryName,
    COUNT(fs.SalesID) AS transaction_count,
    SUM(fs.QuantitySold) AS total_quantity_sold,
    ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
    ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value,
    COUNT(DISTINCT fs.ProductID) AS unique_products_sold,
    COUNT(DISTINCT fs.CustomerID) AS unique_customers,
    RANK() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS sales_rank,
    RANK() OVER (ORDER BY COUNT(fs.SalesID) DESC) AS transaction_rank,
    RANK() OVER (ORDER BY SUM(fs.QuantitySold) DESC) AS quantity_rank
FROM FactSales fs
JOIN DimProduct p ON fs.ProductID = p.ProductID
JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
GROUP BY
    cat.CategoryID,
    cat.CategoryName
ORDER BY sales_rank;

-- =====================================================
-- Monthly Sales Ranking by Category
-- =====================================================

WITH monthly_category_sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        cat.CategoryID,
        cat.CategoryName,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS quantity_sold,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName,
        cat.CategoryID,
        cat.CategoryName
)
SELECT
    Year,
    Month,
    MonthName,
    CategoryName,
    transaction_count,
    quantity_sold,
    total_sales,
    RANK() OVER (PARTITION BY Year, Month ORDER BY total_sales DESC) AS monthly_rank,
    DENSE_RANK() OVER (PARTITION BY Year, Month ORDER BY total_sales DESC) AS monthly_dense_rank
FROM monthly_category_sales
ORDER BY
    Year,
    Month,
    monthly_rank;

-- =====================================================
-- Quarterly Sales Ranking by Category
-- =====================================================

WITH quarterly_category_sales AS (
    SELECT
        d.Year,
        d.Quarter,
        cat.CategoryID,
        cat.CategoryName,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS quantity_sold,
        ROUND(SUM(fs.TotalAmount)::NUMERIC, 2) AS total_sales,
        ROUND(AVG(fs.TotalAmount)::NUMERIC, 2) AS avg_transaction_value
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        d.Quarter,
        cat.CategoryID,
        cat.CategoryName
)
SELECT
    Year,
    Quarter,
    CategoryName,
    transaction_count,
    quantity_sold,
    total_sales,
    avg_transaction_value,
    RANK() OVER (PARTITION BY Year, Quarter ORDER BY total_sales DESC) AS quarterly_rank,
    ROW_NUMBER() OVER (PARTITION BY Year, Quarter ORDER BY total_sales DESC) AS row_number
FROM quarterly_category_sales
ORDER BY
    Year,
    Quarter,
    quarterly_rank;

-- =====================================================
-- Year-over-Year Category Ranking Comparison
-- =====================================================

WITH yearly_category_sales AS (
    SELECT
        d.Year,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS total_sales,
        RANK() OVER (PARTITION BY d.Year ORDER BY SUM(fs.TotalAmount) DESC) AS year_rank
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        d.Year,
        cat.CategoryName
)
SELECT
    CategoryName,
    MAX(CASE WHEN Year = 1996 THEN ROUND(total_sales::NUMERIC, 2) END) AS sales_1996,
    MAX(CASE WHEN Year = 1996 THEN year_rank END) AS rank_1996,
    MAX(CASE WHEN Year = 1997 THEN ROUND(total_sales::NUMERIC, 2) END) AS sales_1997,
    MAX(CASE WHEN Year = 1997 THEN year_rank END) AS rank_1997,
    MAX(CASE WHEN Year = 1998 THEN ROUND(total_sales::NUMERIC, 2) END) AS sales_1998,
    MAX(CASE WHEN Year = 1998 THEN year_rank END) AS rank_1998
FROM yearly_category_sales
GROUP BY CategoryName
ORDER BY
    COALESCE(MAX(CASE WHEN Year = 1998 THEN year_rank END),
             MAX(CASE WHEN Year = 1997 THEN year_rank END),
             MAX(CASE WHEN Year = 1996 THEN year_rank END));

-- =====================================================
-- Category Performance with Market Share
-- =====================================================

WITH category_totals AS (
    SELECT
        cat.CategoryID,
        cat.CategoryName,
        cat.Description,
        SUM(fs.TotalAmount) AS total_sales,
        COUNT(fs.SalesID) AS transaction_count,
        SUM(fs.QuantitySold) AS quantity_sold
    FROM FactSales fs
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY
        cat.CategoryID,
        cat.CategoryName,
        cat.Description
),
overall_total AS (
    SELECT SUM(TotalAmount) AS grand_total
    FROM FactSales
)
SELECT
    ct.CategoryName,
    ct.Description,
    ROUND(ct.total_sales::NUMERIC, 2) AS total_sales,
    ct.transaction_count,
    ct.quantity_sold,
    RANK() OVER (ORDER BY ct.total_sales DESC) AS sales_rank,
    ROUND((ct.total_sales / ot.grand_total * 100)::NUMERIC, 2) AS market_share_pct,
    ROUND(
        (SUM(ct.total_sales) OVER (ORDER BY ct.total_sales DESC) / ot.grand_total * 100)::NUMERIC,
        2
    ) AS cumulative_market_share_pct
FROM category_totals ct
CROSS JOIN overall_total ot
ORDER BY sales_rank;

-- =====================================================
-- Top and Bottom Performing Categories
-- =====================================================

WITH category_performance AS (
    SELECT
        cat.CategoryName,
        SUM(fs.TotalAmount) AS total_sales,
        COUNT(fs.SalesID) AS transaction_count,
        RANK() OVER (ORDER BY SUM(fs.TotalAmount) DESC) AS sales_rank
    FROM FactSales fs
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY cat.CategoryName
)
SELECT
    CategoryName,
    ROUND(total_sales::NUMERIC, 2) AS total_sales,
    transaction_count,
    sales_rank,
    CASE
        WHEN sales_rank <= 3 THEN 'Top Performer'
        WHEN sales_rank >= (SELECT MAX(sales_rank) - 2 FROM category_performance) THEN 'Needs Attention'
        ELSE 'Average Performer'
    END AS performance_category
FROM category_performance
ORDER BY sales_rank;

-- =====================================================
-- Category Ranking with Growth Analysis
-- =====================================================

WITH category_yearly AS (
    SELECT
        d.Year,
        cat.CategoryName,
        SUM(fs.TotalAmount) AS yearly_sales
    FROM FactSales fs
    JOIN DimDate d ON fs.DateID = d.DateID
    JOIN DimProduct p ON fs.ProductID = p.ProductID
    JOIN DimCategory cat ON p.CategoryID = cat.CategoryID
    GROUP BY d.Year, cat.CategoryName
),
category_growth AS (
    SELECT
        CategoryName,
        yearly_sales AS current_year_sales,
        LAG(yearly_sales) OVER (PARTITION BY CategoryName ORDER BY Year) AS previous_year_sales,
        RANK() OVER (ORDER BY yearly_sales DESC) AS current_rank
    FROM category_yearly
    WHERE Year = (SELECT MAX(Year) FROM DimDate WHERE DateID IN (SELECT DateID FROM FactSales))
)
SELECT
    CategoryName,
    ROUND(current_year_sales::NUMERIC, 2) AS current_year_sales,
    ROUND(previous_year_sales::NUMERIC, 2) AS previous_year_sales,
    current_rank AS sales_rank,
    ROUND(
        ((current_year_sales - previous_year_sales) / NULLIF(previous_year_sales, 0) * 100)::NUMERIC,
        2
    ) AS growth_rate_pct
FROM category_growth
ORDER BY current_rank;
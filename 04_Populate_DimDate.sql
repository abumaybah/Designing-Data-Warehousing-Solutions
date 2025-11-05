-- =====================================================
-- Script: 04_Populate_DimDate.sql
-- Purpose: Populate DimDate dimension table
-- Author: [Your Name]
-- Date: 2025-11-04
-- Description: Generates date dimension records based on
--              the date range in staging_orders
-- =====================================================

-- Clear existing data
TRUNCATE TABLE DimDate CASCADE;

-- Generate date dimension based on order dates
-- This creates a date record for each day in the range
INSERT INTO DimDate (DateID, Date, Day, Month, Year, Quarter, WeekOfYear, MonthName, DayOfWeek, DayName)
SELECT
    TO_CHAR(date_series, 'YYYYMMDD')::INTEGER AS DateID,
    date_series AS Date,
    EXTRACT(DAY FROM date_series)::INTEGER AS Day,
    EXTRACT(MONTH FROM date_series)::INTEGER AS Month,
    EXTRACT(YEAR FROM date_series)::INTEGER AS Year,
    EXTRACT(QUARTER FROM date_series)::INTEGER AS Quarter,
    EXTRACT(WEEK FROM date_series)::INTEGER AS WeekOfYear,
    TO_CHAR(date_series, 'Month') AS MonthName,
    EXTRACT(DOW FROM date_series)::INTEGER AS DayOfWeek,
    TO_CHAR(date_series, 'Day') AS DayName
FROM (
    SELECT generate_series(
        (SELECT MIN(OrderDate) FROM staging_orders),
        (SELECT MAX(OrderDate) FROM staging_orders),
        '1 day'::INTERVAL
    )::DATE AS date_series
) dates;

-- Add additional dates if needed (future dates for ongoing operations)
-- This extends the date dimension 1 year beyond the last order date
INSERT INTO DimDate (DateID, Date, Day, Month, Year, Quarter, WeekOfYear, MonthName, DayOfWeek, DayName)
SELECT
    TO_CHAR(date_series, 'YYYYMMDD')::INTEGER AS DateID,
    date_series AS Date,
    EXTRACT(DAY FROM date_series)::INTEGER AS Day,
    EXTRACT(MONTH FROM date_series)::INTEGER AS Month,
    EXTRACT(YEAR FROM date_series)::INTEGER AS Year,
    EXTRACT(QUARTER FROM date_series)::INTEGER AS Quarter,
    EXTRACT(WEEK FROM date_series)::INTEGER AS WeekOfYear,
    TO_CHAR(date_series, 'Month') AS MonthName,
    EXTRACT(DOW FROM date_series)::INTEGER AS DayOfWeek,
    TO_CHAR(date_series, 'Day') AS DayName
FROM (
    SELECT generate_series(
        (SELECT MAX(OrderDate) + INTERVAL '1 day' FROM staging_orders),
        (SELECT MAX(OrderDate) + INTERVAL '1 year' FROM staging_orders),
        '1 day'::INTERVAL
    )::DATE AS date_series
) dates
ON CONFLICT (DateID) DO NOTHING;

-- Verify DimDate population
SELECT
    'DimDate Population Summary' AS summary,
    COUNT(*) AS total_dates,
    MIN(Date) AS min_date,
    MAX(Date) AS max_date,
    COUNT(DISTINCT Year) AS year_count,
    COUNT(DISTINCT Month) AS unique_months
FROM DimDate;

-- Display sample records
SELECT
    DateID,
    Date,
    Day,
    Month,
    MonthName,
    Year,
    Quarter,
    WeekOfYear,
    DayName
FROM DimDate
ORDER BY Date
LIMIT 10;
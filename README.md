# Data Warehousing Solution - Northwind Database

## Project Overview

This project implements a complete Data Warehousing (DWH) solution for the Northwind database, including staging tables, a star schema design, ETL processes, and comprehensive business intelligence reports.

## Author Information

**Replace with your details:**

-   Author: [Your Name]
-   Date: November 04, 2025
-   Course: Data Warehousing Solutions

## Project Structure

The implementation consists of 13 SQL scripts that should be executed in order:

1. **01_Create_Staging_Tables.sql** - Creates staging tables for ETL
2. **02_Create_Star_Schema.sql** - Creates dimension and fact tables
3. **03_Load_Staging_Tables.sql** - Loads data from source to staging
4. **04_Populate_DimDate.sql** - Populates the date dimension
5. **05_Load_Dimension_Tables.sql** - Loads all dimension tables
6. **06_Load_FactSales.sql** - Loads the fact table
7. **07_Report_Sales_Trends_Monthly.sql** - Sales trends report
8. **08_Report_Top_Products.sql** - Top products analysis
9. **09_Report_Top_Customers.sql** - Top customers analysis
10. **10_Report_First_Week_Sales.sql** - First week sales report
11. **11_Report_Weekly_Sales_Categories.sql** - Weekly sales report
12. **12_Report_Median_Sales.sql** - Median sales analysis
13. **13_Report_Sales_Ranking.sql** - Category ranking report

## Prerequisites

-   PostgreSQL database (version 12 or higher recommended)
-   Access to the Northwind database (northwind_pg)
-   Database user with CREATE, INSERT, SELECT permissions
-   PostgreSQL client (psql, pgAdmin, DBeaver, etc.)

## Installation Steps

### Step 1: Prepare Your Environment

Ensure you have a working PostgreSQL installation with the Northwind database loaded.

### Step 2: Execute Scripts in Order

Execute each script in numerical order. **Do not skip any scripts** as they have dependencies on each other.

```bash
# Using psql command line
psql -U your_username -d your_database -f 01_Create_Staging_Tables.sql
psql -U your_username -d your_database -f 02_Create_Star_Schema.sql
# ... continue with remaining scripts
```

### Step 3: Verify Each Stage

After each script execution:

-   Check for any error messages
-   Review the output for record counts
-   Verify data quality checks pass

## Star Schema Design

### Dimension Tables

1. **DimDate** - Calendar dimension with date attributes

    - Primary Key: DateID
    - Contains: Date, Day, Month, Year, Quarter, WeekOfYear

2. **DimCustomer** - Customer information

    - Primary Key: CustomerID
    - Contains: Company details, contact info, location

3. **DimProduct** - Product information

    - Primary Key: ProductID
    - Contains: Product details, pricing, inventory

4. **DimEmployee** - Employee information

    - Primary Key: EmployeeID
    - Contains: Personal details, job info, location

5. **DimCategory** - Product categories

    - Primary Key: CategoryID
    - Contains: Category name and description

6. **DimShipper** - Shipping companies

    - Primary Key: ShipperID
    - Contains: Company name and phone

7. **DimSupplier** - Product suppliers
    - Primary Key: SupplierID
    - Contains: Company details and contact info

### Fact Table

**FactSales** - Sales transactions

-   Primary Key: SalesID (auto-generated)
-   Foreign Keys: Links to all dimension tables
-   Measures: QuantitySold, UnitPrice, Discount, TotalAmount, TaxAmount
-   Grain: One row per order line item

## Business Reports

### 1. Sales Trends per Product Category Monthly

Shows average sales, quantities, and transaction counts for January, February, and March grouped by category.

**Key Metrics:**

-   Average sales amount
-   Total quantity sold
-   Transaction count
-   Month-over-month growth

### 2. Top Products by Transactions and Sales

Identifies top 5 products by:

-   Number of transactions
-   Total sales amount
-   Tax amount collected
-   Includes category information

### 3. Top Five Customers

Analyzes customers by:

-   Transaction count
-   Total purchase amount
-   Average transaction value
-   Loyalty metrics

### 4. Sales Chart for First Week

Shows sales performance for days 1-7 of each month:

-   Daily sales amounts
-   Quantities sold
-   Comparison across months
-   Performance vs monthly average

### 5. Weekly Sales Report by Categories

Provides weekly breakdown with monthly totals:

-   Weekly sales by category
-   Monthly aggregations
-   Percentage of monthly sales
-   Year-long trends

### 6. Median Sales Value

Calculates median monthly sales using PERCENTILE_CONT:

-   By product category
-   By customer country
-   Includes quartile analysis
-   Shows statistical distribution

### 7. Sales Ranking by Categories

Ranks categories using RANK() function:

-   Overall performance ranking
-   Monthly rankings
-   Quarterly comparisons
-   Market share analysis
-   Year-over-year trends

## Data Quality Checks

Each loading script includes validation queries:

-   Record count verification
-   NULL value checks
-   Referential integrity validation
-   Data totals reconciliation

## Performance Optimization

The schema includes:

-   Primary keys on all tables
-   Foreign key constraints for referential integrity
-   Strategic indexes on frequently queried columns
-   Composite indexes for common query patterns

## Common Issues and Solutions

### Issue 1: Missing Source Tables

**Error:** "relation 'customers' does not exist"
**Solution:** Ensure Northwind database is properly loaded. Table names are case-sensitive.

### Issue 2: Data Type Mismatches

**Error:** Type conversion errors during INSERT
**Solution:** Check source data types match staging table definitions.

### Issue 3: Foreign Key Violations

**Error:** "violates foreign key constraint"
**Solution:** Ensure dimension tables are loaded before fact table.

### Issue 4: Insufficient Permissions

**Error:** "permission denied"
**Solution:** Grant necessary permissions: CREATE, INSERT, SELECT, UPDATE, DELETE.

## Customization Tips

### Adjusting Date Range

Modify the date range in `04_Populate_DimDate.sql`:

```sql
-- Change the generate_series parameters
SELECT generate_series(
    '1996-01-01'::DATE,  -- Start date
    '1998-12-31'::DATE,  -- End date
    '1 day'::INTERVAL
)
```

### Adding Business Rules

Modify `06_Load_FactSales.sql` to include custom calculations:

```sql
-- Example: Different tax rate
(od.Quantity * od.UnitPrice * (1 - od.Discount) * 0.15) AS TaxAmount
```

### Filtering Data

Add WHERE clauses to exclude certain records:

```sql
WHERE o.OrderDate >= '1997-01-01'  -- Only recent data
AND p.Discontinued = FALSE          -- Only active products
```

## Validation Queries

Run these after completion to verify success:

```sql
-- Check all tables are populated
SELECT 'Staging Tables' AS stage,
       (SELECT COUNT(*) FROM staging_customers) AS customers,
       (SELECT COUNT(*) FROM staging_orders) AS orders;

-- Verify fact table integrity
SELECT COUNT(*) AS total_sales,
       COUNT(DISTINCT CustomerID) AS unique_customers,
       COUNT(DISTINCT ProductID) AS unique_products,
       ROUND(SUM(TotalAmount)::NUMERIC, 2) AS total_revenue
FROM FactSales;

-- Check for orphaned records
SELECT 'Orphaned Sales' AS check_type, COUNT(*)
FROM FactSales f
LEFT JOIN DimCustomer c ON f.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL;
```

## Performance Benchmarks

Expected execution times (approximate):

-   Staging table creation: < 1 second
-   Star schema creation: < 1 second
-   Data loading to staging: 1-5 seconds
-   Dimension loading: 1-5 seconds
-   Fact table loading: 5-15 seconds
-   Report queries: 0.1-2 seconds each

## Maintenance

### Regular Tasks

1. Monitor table sizes and indexes
2. Update statistics: `ANALYZE FactSales;`
3. Vacuum tables periodically: `VACUUM ANALYZE;`
4. Review query performance
5. Archive old data if needed

### Incremental Loads

For ongoing operations, modify scripts to:

-   Load only new/changed records
-   Use timestamp columns for change detection
-   Implement slowly changing dimensions (SCD) if needed

## Submission Checklist

Before submitting, ensure:

-   [ ] All 13 SQL files are created
-   [ ] Files are named correctly with your name
-   [ ] All scripts execute without errors
-   [ ] Comments are clear and comprehensive
-   [ ] Data quality checks pass
-   [ ] All 7 business reports produce results
-   [ ] README is updated with your information
-   [ ] Files are committed to Git repository
-   [ ] Repository link is provided

## Additional Resources

-   PostgreSQL Documentation: https://www.postgresql.org/docs/
-   Star Schema Design Best Practices
-   SQL Window Functions Reference
-   Data Warehousing Concepts

## Contact

For questions or issues:

-   Instructor: [Instructor Contact]
-   Email: [Your Email]
-   Repository: [Your Git Repository URL]

---

**Note:** This implementation follows standard data warehousing practices including proper normalization for dimensions, denormalization for fact tables, and comprehensive indexing strategies for optimal query performance.

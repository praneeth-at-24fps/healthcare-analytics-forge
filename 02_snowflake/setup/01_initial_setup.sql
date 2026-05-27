-- ============================================================================
-- HEALTHCARE ANALYTICS - INITIAL SNOWFLAKE SETUP
-- ============================================================================
-- Purpose: Set up database, schemas, and warehouse for healthcare analytics
-- Author: You!
-- Date: 2026-01-05
-- ============================================================================

-- Step 1: Use ACCOUNTADMIN role for setup
USE ROLE ACCOUNTADMIN;

-- Step 2: Create the main database
CREATE DATABASE IF NOT EXISTS HEALTHCARE_ANALYTICS
    COMMENT = 'Healthcare analytics data pipeline - ICU data';

-- Step 3: Create schemas for each layer
CREATE SCHEMA IF NOT EXISTS HEALTHCARE_ANALYTICS.BRONZE
    COMMENT = 'Bronze layer - Raw data from CSV files';

CREATE SCHEMA IF NOT EXISTS HEALTHCARE_ANALYTICS.SILVER
    COMMENT = 'Silver layer - Cleaned and enriched data';

CREATE SCHEMA IF NOT EXISTS HEALTHCARE_ANALYTICS.GOLD
    COMMENT = 'Gold layer - Star schema for analytics';

-- Step 4: Create warehouse
CREATE WAREHOUSE IF NOT EXISTS HEALTHCARE_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 300          -- Suspend after 5 minutes of inactivity
    AUTO_RESUME = TRUE           -- Auto-resume when queried
    INITIALLY_SUSPENDED = FALSE  -- Start it up now
    COMMENT = 'Warehouse for healthcare analytics workloads';

-- Step 5: Set context
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA BRONZE;

-- Step 6: Verify setup
SHOW DATABASES LIKE 'HEALTHCARE_ANALYTICS';
SHOW SCHEMAS IN DATABASE HEALTHCARE_ANALYTICS;
SHOW WAREHOUSES LIKE 'HEALTHCARE_WH';

-- ============================================================================
-- SETUP COMPLETE! ✅
-- ============================================================================
-- Next step: Create bronze tables (01_create_bronze_tables.sql)
-- ============================================================================

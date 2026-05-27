-- ============================================================================
-- HEALTHCARE ANALYTICS - CREATE BRONZE TABLES
-- ============================================================================
-- Purpose: Create raw data tables matching CSV structure
-- Layer: Bronze (Raw Data)
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA BRONZE;

-- ============================================================================
-- TABLE 1: BRONZE_PATIENTS
-- ============================================================================
-- Source: patients_cleaned.csv
-- Description: Patient demographics and information
-- ============================================================================

CREATE OR REPLACE TABLE BRONZE_PATIENTS (
    -- Identifiers
    ID VARCHAR(100) PRIMARY KEY,
    SSN VARCHAR(20),
    DRIVERS VARCHAR(50),
    PASSPORT VARCHAR(50),
    
    -- Demographics
    PREFIX VARCHAR(10),
    MIDDLE VARCHAR(100),
    SUFFIX VARCHAR(10),
    MAIDEN VARCHAR(100),
    MARITAL VARCHAR(20),
    RACE VARCHAR(50),
    ETHNICITY VARCHAR(50),
    GENDER VARCHAR(20),
    
    -- Dates
    BIRTHDATE DATE,
    DEATHDATE DATE,
    
    -- Location
    BIRTHPLACE VARCHAR(200),
    COUNTY VARCHAR(100),
    FIPS VARCHAR(20),
    LAT FLOAT,
    LON FLOAT,
    
    -- Financial
    HEALTHCARE_EXPENSES FLOAT,
    HEALTHCARE_COVERAGE FLOAT,
    INCOME FLOAT,
    
    -- Metadata
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Bronze layer - Raw patient data from CSV';

-- ============================================================================
-- TABLE 2: BRONZE_CONDITIONS
-- ============================================================================
-- Source: conditions_cleaned.csv
-- Description: Medical conditions with SNOMED codes
-- ============================================================================

CREATE OR REPLACE TABLE BRONZE_CONDITIONS (
    -- Identifiers
    PATIENT VARCHAR(100),  -- FK to BRONZE_PATIENTS.ID
    
    -- Condition Details
    STARTT DATE,
    STOPP DATE,
    SYSTEM VARCHAR(200),
    CODE VARCHAR(50),
    DESCRIPTION VARCHAR(500),
    
    -- Metadata
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Bronze layer - Raw medical conditions data from CSV';

-- ============================================================================
-- TABLE 3: BRONZE_ENCOUNTERS
-- ============================================================================
-- Source: encounters_cleaned.csv
-- Description: Healthcare encounters/visits
-- ============================================================================

CREATE OR REPLACE TABLE BRONZE_ENCOUNTERS (
    -- Identifiers
    ID VARCHAR(100) PRIMARY KEY,
    PATIENT VARCHAR(100),      -- FK to BRONZE_PATIENTS.ID
    ORGANIZATION VARCHAR(100),
    PROVIDER VARCHAR(100),
    PAYER VARCHAR(100),
    
    -- Encounter Details
    ENCOUNTERCLASS VARCHAR(50),
    CODE VARCHAR(50),
    DESCRIPTION VARCHAR(500),
    
    -- Dates
    STARTT TIMESTAMP_NTZ,
    STOPP TIMESTAMP_NTZ,
    
    -- Financial
    BASE_ENCOUNTER_COST FLOAT,
    TOTAL_CLAIM_COST FLOAT,
    PAYER_COVERAGE FLOAT,
    
    -- Additional Fields
    REASONCODE VARCHAR(50),
    REASONDESCRIPTION VARCHAR(500),
    
    -- Metadata
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Bronze layer - Raw encounters data from CSV';

-- ============================================================================
-- VERIFY TABLE CREATION
-- ============================================================================

SHOW TABLES IN SCHEMA BRONZE;

SELECT 
    'BRONZE_PATIENTS' AS TABLE_NAME,
    COUNT(*) AS COLUMN_COUNT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'BRONZE' AND TABLE_NAME = 'BRONZE_PATIENTS'

UNION ALL

SELECT 
    'BRONZE_CONDITIONS' AS TABLE_NAME,
    COUNT(*) AS COLUMN_COUNT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'BRONZE' AND TABLE_NAME = 'BRONZE_CONDITIONS'

UNION ALL

SELECT 
    'BRONZE_ENCOUNTERS' AS TABLE_NAME,
    COUNT(*) AS COLUMN_COUNT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'BRONZE' AND TABLE_NAME = 'BRONZE_ENCOUNTERS';

-- ============================================================================
-- TABLES CREATED! ✅
-- ============================================================================
-- Next step: Load data from CSV files
-- Use Snowflake Web UI or stage loading (02_load_data_from_stage.sql)
-- ============================================================================

-- ============================================================================
-- HEALTHCARE ANALYTICS - LOAD DATA FROM STAGE (OPTIONAL)
-- ============================================================================
-- Purpose: Load CSV files into Bronze tables using Snowflake stage
-- Note: This is an ALTERNATIVE to Web UI loading
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA BRONZE;

-- ============================================================================
-- STEP 1: CREATE INTERNAL STAGE
-- ============================================================================

CREATE OR REPLACE STAGE HEALTHCARE_STAGE
    COMMENT = 'Internal stage for healthcare CSV files';

-- ============================================================================
-- STEP 2: UPLOAD FILES TO STAGE
-- ============================================================================
-- You need to do this via:
-- Option A: Snowflake Web UI (Data > Stages > HEALTHCARE_STAGE > Upload)
-- Option B: SnowSQL command line:
--   PUT file://d:/forge/healthcare-analytics/01_data/patients_cleaned.csv @HEALTHCARE_STAGE;
--   PUT file://d:/forge/healthcare-analytics/01_data/conditions_cleaned.csv @HEALTHCARE_STAGE;
--   PUT file://d:/forge/healthcare-analytics/01_data/encounters_cleaned.csv @HEALTHCARE_STAGE;
-- ============================================================================

-- Verify files are in stage
LIST @HEALTHCARE_STAGE;

-- ============================================================================
-- STEP 3: LOAD DATA USING COPY INTO
-- ============================================================================

-- Load PATIENTS data
COPY INTO BRONZE_PATIENTS (
    ID, BIRTHDATE, DEATHDATE, SSN, DRIVERS, PASSPORT, PREFIX, MIDDLE, SUFFIX,
    MAIDEN, MARITAL, RACE, ETHNICITY, GENDER, BIRTHPLACE, COUNTY, FIPS,
    LAT, LON, HEALTHCARE_EXPENSES, HEALTHCARE_COVERAGE, INCOME
)
FROM @HEALTHCARE_STAGE/patients_cleaned.csv
FILE_FORMAT = (
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
)
ON_ERROR = 'CONTINUE';

-- Load CONDITIONS data
COPY INTO BRONZE_CONDITIONS (
    STARTT, STOPP, PATIENT, SYSTEM, CODE, DESCRIPTION
)
FROM @HEALTHCARE_STAGE/conditions_cleaned.csv
FILE_FORMAT = (
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
)
ON_ERROR = 'CONTINUE';

-- Load ENCOUNTERS data
COPY INTO BRONZE_ENCOUNTERS (
    ID, STARTT, STOPP, PATIENT, ORGANIZATION, PROVIDER, PAYER,
    ENCOUNTERCLASS, CODE, DESCRIPTION, BASE_ENCOUNTER_COST,
    TOTAL_CLAIM_COST, PAYER_COVERAGE, REASONCODE, REASONDESCRIPTION
)
FROM @HEALTHCARE_STAGE/encounters_cleaned.csv
FILE_FORMAT = (
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
)
ON_ERROR = 'CONTINUE';

-- ============================================================================
-- STEP 4: VERIFY LOAD
-- ============================================================================

SELECT 'BRONZE_PATIENTS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM BRONZE_PATIENTS
UNION ALL
SELECT 'BRONZE_CONDITIONS', COUNT(*) FROM BRONZE_CONDITIONS
UNION ALL
SELECT 'BRONZE_ENCOUNTERS', COUNT(*) FROM BRONZE_ENCOUNTERS;

-- ============================================================================
-- DATA LOADED! ✅
-- ============================================================================
-- Next step: Verify data quality (03_verify_bronze_data.sql)
-- ============================================================================

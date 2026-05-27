-- ============================================================================
-- HEALTHCARE ANALYTICS - VERIFY BRONZE DATA
-- ============================================================================
-- Purpose: Validate data loaded correctly into Bronze tables
-- Run these queries after loading data
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA BRONZE;

-- ============================================================================
-- 1. ROW COUNTS
-- ============================================================================
-- Compare these to your CSV file row counts

SELECT 'BRONZE_PATIENTS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM BRONZE_PATIENTS
UNION ALL
SELECT 'BRONZE_CONDITIONS', COUNT(*) FROM BRONZE_CONDITIONS
UNION ALL
SELECT 'BRONZE_ENCOUNTERS', COUNT(*) FROM BRONZE_ENCOUNTERS
ORDER BY TABLE_NAME;

-- ============================================================================
-- 2. SAMPLE DATA - PATIENTS
-- ============================================================================

SELECT *
FROM BRONZE_PATIENTS
LIMIT 10;

-- Check for nulls in key columns
SELECT 
    COUNT(*) AS TOTAL_ROWS,
    COUNT(ID) AS ID_COUNT,
    COUNT(BIRTHDATE) AS BIRTHDATE_COUNT,
    COUNT(GENDER) AS GENDER_COUNT,
    COUNT(RACE) AS RACE_COUNT,
    COUNT(INCOME) AS INCOME_COUNT
FROM BRONZE_PATIENTS;

-- ============================================================================
-- 3. SAMPLE DATA - CONDITIONS
-- ============================================================================

SELECT *
FROM BRONZE_CONDITIONS
LIMIT 10;

-- Most common conditions
SELECT 
    DESCRIPTION,
    COUNT(*) AS CONDITION_COUNT
FROM BRONZE_CONDITIONS
GROUP BY DESCRIPTION
ORDER BY CONDITION_COUNT DESC
LIMIT 10;

-- ============================================================================
-- 4. SAMPLE DATA - ENCOUNTERS
-- ============================================================================

SELECT *
FROM BRONZE_ENCOUNTERS
LIMIT 10;

-- Encounter types
SELECT 
    ENCOUNTERCLASS,
    COUNT(*) AS ENCOUNTER_COUNT,
    AVG(TOTAL_CLAIM_COST) AS AVG_COST
FROM BRONZE_ENCOUNTERS
GROUP BY ENCOUNTERCLASS
ORDER BY ENCOUNTER_COUNT DESC;

-- ============================================================================
-- 5. DATA QUALITY CHECKS
-- ============================================================================

-- Check for orphaned encounters (encounters without patients)
SELECT 
    COUNT(*) AS ORPHANED_ENCOUNTERS
FROM BRONZE_ENCOUNTERS e
LEFT JOIN BRONZE_PATIENTS p ON e.PATIENT = p.ID
WHERE p.ID IS NULL;

-- Check for orphaned conditions
SELECT 
    COUNT(*) AS ORPHANED_CONDITIONS
FROM BRONZE_CONDITIONS c
LEFT JOIN BRONZE_PATIENTS p ON c.PATIENT = p.ID
WHERE p.ID IS NULL;

-- ============================================================================
-- 6. DATE RANGES
-- ============================================================================

-- Patient birth dates
SELECT 
    MIN(BIRTHDATE) AS EARLIEST_BIRTH,
    MAX(BIRTHDATE) AS LATEST_BIRTH
FROM BRONZE_PATIENTS;

-- Date range
SELECT 
    MIN(STARTT) AS EARLIEST_ENCOUNTER,
    MAX(STARTT) AS LATEST_ENCOUNTER
FROM BRONZE_ENCOUNTERS;

-- Condition date range
SELECT 
    MIN(STARTT) AS EARLIEST_CONDITION,
    MAX(STARTT) AS LATEST_CONDITION
FROM BRONZE_CONDITIONS;

-- ============================================================================
-- 7. CROSS-TABLE ANALYSIS
-- ============================================================================

-- Patients with encounters
SELECT 
    COUNT(DISTINCT p.ID) AS TOTAL_PATIENTS,
    COUNT(DISTINCT e.PATIENT) AS PATIENTS_WITH_ENCOUNTERS,
    ROUND(COUNT(DISTINCT e.PATIENT) * 100.0 / COUNT(DISTINCT p.ID), 2) AS COVERAGE_PCT
FROM BRONZE_PATIENTS p
LEFT JOIN BRONZE_ENCOUNTERS e ON p.ID = e.PATIENT;

-- Encounters per patient
SELECT 
    AVG(ENCOUNTER_COUNT) AS AVG_ENCOUNTERS_PER_PATIENT,
    MIN(ENCOUNTER_COUNT) AS MIN_ENCOUNTERS,
    MAX(ENCOUNTER_COUNT) AS MAX_ENCOUNTERS
FROM (
    SELECT 
        PATIENT,
        COUNT(*) AS ENCOUNTER_COUNT
    FROM BRONZE_ENCOUNTERS
    GROUP BY PATIENT
);

-- ============================================================================
-- 8. FINANCIAL SUMMARY
-- ============================================================================

-- Total healthcare costs
SELECT 
    SUM(TOTAL_CLAIM_COST) AS TOTAL_CLAIMS,
    SUM(PAYER_COVERAGE) AS TOTAL_PAYER_COVERAGE,
    SUM(TOTAL_CLAIM_COST - PAYER_COVERAGE) AS PATIENT_OUT_OF_POCKET,
    AVG(TOTAL_CLAIM_COST) AS AVG_CLAIM_COST
FROM BRONZE_ENCOUNTERS;

-- Patient expenses
SELECT 
    SUM(HEALTHCARE_EXPENSES) AS TOTAL_PATIENT_EXPENSES,
    AVG(HEALTHCARE_EXPENSES) AS AVG_PATIENT_EXPENSES,
    SUM(HEALTHCARE_COVERAGE) AS TOTAL_COVERAGE,
    AVG(INCOME) AS AVG_PATIENT_INCOME
FROM BRONZE_PATIENTS;

-- ============================================================================
-- VERIFICATION COMPLETE! ✅
-- ============================================================================
-- Review the results above and ensure:
-- 1. Row counts match your CSV files
-- 2. No unexpected nulls in key columns
-- 3. No orphaned records
-- 4. Date ranges look reasonable
-- 5. Financial numbers make sense
-- ============================================================================
-- Next step: Phase 3 - dbt transformations
-- ============================================================================

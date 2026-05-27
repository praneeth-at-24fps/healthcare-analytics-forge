-- ============================================================================
-- QUICK SCHEMA CHECK - Healthcare Analytics
-- ============================================================================
-- Purpose: Quick verification of all layers (Bronze, Silver, Gold)
-- Run this in Snowflake to verify your complete data pipeline
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;

-- ============================================================================
-- 1. SHOW ALL SCHEMAS
-- ============================================================================

SHOW SCHEMAS IN DATABASE HEALTHCARE_ANALYTICS;

-- ============================================================================
-- 2. BRONZE LAYER - Raw Data Tables
-- ============================================================================

USE SCHEMA BRONZE;
SHOW TABLES;

-- Row counts
SELECT 'BRONZE_PATIENTS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM BRONZE_PATIENTS
UNION ALL
SELECT 'BRONZE_CONDITIONS', COUNT(*) FROM BRONZE_CONDITIONS
UNION ALL
SELECT 'BRONZE_ENCOUNTERS', COUNT(*) FROM BRONZE_ENCOUNTERS
ORDER BY TABLE_NAME;

-- ============================================================================
-- 3. SILVER LAYER - Staging Views
-- ============================================================================

USE SCHEMA SILVER;
SHOW VIEWS;

-- Row counts
SELECT 'STG_PATIENTS' AS VIEW_NAME, COUNT(*) AS ROW_COUNT FROM STG_PATIENTS
UNION ALL
SELECT 'STG_CONDITIONS', COUNT(*) FROM STG_CONDITIONS
UNION ALL
SELECT 'STG_ENCOUNTERS', COUNT(*) FROM STG_ENCOUNTERS
ORDER BY VIEW_NAME;

-- ============================================================================
-- 4. GOLD LAYER - Star Schema Tables
-- ============================================================================

USE SCHEMA GOLD;
SHOW TABLES;

-- Row counts for all dimensions and fact
SELECT 'DIM_PATIENT' AS TABLE_NAME, COUNT(*) AS ROW_COUNT, 'Dimension' AS TABLE_TYPE FROM DIM_PATIENT
UNION ALL
SELECT 'DIM_TIME', COUNT(*), 'Dimension' FROM DIM_TIME
UNION ALL
SELECT 'DIM_CONDITION', COUNT(*), 'Dimension' FROM DIM_CONDITION
UNION ALL
SELECT 'DIM_PROVIDER', COUNT(*), 'Dimension' FROM DIM_PROVIDER
UNION ALL
SELECT 'DIM_ORGANIZATION', COUNT(*), 'Dimension' FROM DIM_ORGANIZATION
UNION ALL
SELECT 'FACT_ENCOUNTERS', COUNT(*), 'Fact' FROM FACT_ENCOUNTERS
ORDER BY TABLE_TYPE, TABLE_NAME;

-- ============================================================================
-- 5. COLUMN COUNTS FOR EACH TABLE
-- ============================================================================

SELECT 
    TABLE_SCHEMA,
    TABLE_NAME,
    COUNT(*) AS COLUMN_COUNT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA IN ('BRONZE', 'SILVER', 'GOLD')
GROUP BY TABLE_SCHEMA, TABLE_NAME
ORDER BY TABLE_SCHEMA, TABLE_NAME;

-- ============================================================================
-- 6. SAMPLE DATA FROM EACH GOLD TABLE
-- ============================================================================

-- Sample from DIM_PATIENT
SELECT 'DIM_PATIENT' AS SOURCE, * FROM DIM_PATIENT LIMIT 3;

-- Sample from DIM_TIME (recent dates)
SELECT 'DIM_TIME' AS SOURCE, * FROM DIM_TIME 
WHERE full_date >= '2024-01-01' 
ORDER BY full_date DESC 
LIMIT 5;

-- Sample from DIM_CONDITION (top conditions)
SELECT 'DIM_CONDITION' AS SOURCE, * FROM DIM_CONDITION 
ORDER BY total_patients_with_condition DESC 
LIMIT 5;

-- Sample from DIM_PROVIDER (top providers)
SELECT 'DIM_PROVIDER' AS SOURCE, * FROM DIM_PROVIDER 
ORDER BY total_encounters DESC 
LIMIT 5;

-- Sample from DIM_ORGANIZATION (top organizations)
SELECT 'DIM_ORGANIZATION' AS SOURCE, * FROM DIM_ORGANIZATION 
ORDER BY total_encounters DESC 
LIMIT 5;

-- Sample from FACT_ENCOUNTERS
SELECT 'FACT_ENCOUNTERS' AS SOURCE, * FROM FACT_ENCOUNTERS LIMIT 5;

-- ============================================================================
-- 7. DATA QUALITY CHECKS
-- ============================================================================

-- Check for nulls in fact table keys
SELECT 
    COUNT(*) AS total_encounters,
    COUNT(patient_id) AS has_patient_id,
    COUNT(provider_id) AS has_provider_id,
    COUNT(organization_id) AS has_organization_id,
    COUNT(encounter_date_key) AS has_date_key,
    COUNT(*) - COUNT(patient_id) AS missing_patient_id,
    COUNT(*) - COUNT(provider_id) AS missing_provider_id,
    COUNT(*) - COUNT(organization_id) AS missing_organization_id,
    COUNT(*) - COUNT(encounter_date_key) AS missing_date_key
FROM FACT_ENCOUNTERS;

-- Check dimension sizes
SELECT 
    'Patients' AS dimension,
    COUNT(*) AS count,
    'Expected: ~number of unique patients' AS note
FROM DIM_PATIENT
UNION ALL
SELECT 
    'Time Periods',
    COUNT(*),
    'Expected: ~2000 dates (2020-2025)'
FROM DIM_TIME
UNION ALL
SELECT 
    'Conditions',
    COUNT(*),
    'Expected: unique condition codes'
FROM DIM_CONDITION
UNION ALL
SELECT 
    'Providers',
    COUNT(*),
    'Expected: unique provider IDs'
FROM DIM_PROVIDER
UNION ALL
SELECT 
    'Organizations',
    COUNT(*),
    'Expected: unique organization IDs'
FROM DIM_ORGANIZATION;

-- ============================================================================
-- 8. STAR SCHEMA RELATIONSHIP CHECK
-- ============================================================================

-- Verify fact table connects to all dimensions
SELECT 
    'Fact to Patient' AS relationship,
    COUNT(DISTINCT f.patient_id) AS fact_keys,
    COUNT(DISTINCT p.patient_id) AS dim_keys,
    COUNT(DISTINCT f.patient_id) - COUNT(DISTINCT p.patient_id) AS orphaned_keys
FROM FACT_ENCOUNTERS f
LEFT JOIN DIM_PATIENT p ON f.patient_id = p.patient_id

UNION ALL

SELECT 
    'Fact to Time',
    COUNT(DISTINCT f.encounter_date_key),
    COUNT(DISTINCT t.date_key),
    COUNT(DISTINCT f.encounter_date_key) - COUNT(DISTINCT t.date_key)
FROM FACT_ENCOUNTERS f
LEFT JOIN DIM_TIME t ON f.encounter_date_key = t.date_key

UNION ALL

SELECT 
    'Fact to Provider',
    COUNT(DISTINCT f.provider_id),
    COUNT(DISTINCT p.provider_id),
    COUNT(DISTINCT f.provider_id) - COUNT(DISTINCT p.provider_id)
FROM FACT_ENCOUNTERS f
LEFT JOIN DIM_PROVIDER p ON f.provider_id = p.provider_id

UNION ALL

SELECT 
    'Fact to Organization',
    COUNT(DISTINCT f.organization_id),
    COUNT(DISTINCT o.organization_id),
    COUNT(DISTINCT f.organization_id) - COUNT(DISTINCT o.organization_id)
FROM FACT_ENCOUNTERS f
LEFT JOIN DIM_ORGANIZATION o ON f.organization_id = o.organization_id;

-- ============================================================================
-- 9. SUMMARY STATISTICS
-- ============================================================================

SELECT 
    'Total Patients' AS metric,
    COUNT(*) AS value
FROM DIM_PATIENT
UNION ALL
SELECT 
    'Total Encounters',
    COUNT(*)
FROM FACT_ENCOUNTERS
UNION ALL
SELECT 
    'Total Healthcare Cost',
    ROUND(SUM(total_cost), 2)
FROM FACT_ENCOUNTERS
UNION ALL
SELECT 
    'Avg Encounter Cost',
    ROUND(AVG(total_cost), 2)
FROM FACT_ENCOUNTERS
UNION ALL
SELECT 
    'Total Conditions Tracked',
    COUNT(*)
FROM DIM_CONDITION
UNION ALL
SELECT 
    'Total Providers',
    COUNT(*)
FROM DIM_PROVIDER
UNION ALL
SELECT 
    'Total Organizations',
    COUNT(*)
FROM DIM_ORGANIZATION;

-- ============================================================================
-- SCHEMA CHECK COMPLETE! ✅
-- ============================================================================
-- Review the results above to verify:
-- 1. All tables exist in each layer
-- 2. Row counts look reasonable
-- 3. No orphaned keys in relationships
-- 4. Data quality checks pass
-- ============================================================================

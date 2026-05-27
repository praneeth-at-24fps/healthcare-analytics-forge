-- ============================================================================
-- VERIFY GOLD LAYER - Star Schema
-- ============================================================================
-- Purpose: Verify all dimension and fact tables were created successfully
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA GOLD;

-- ============================================================================
-- 1. SHOW ALL TABLES IN GOLD SCHEMA
-- ============================================================================

SHOW TABLES IN SCHEMA GOLD;

-- ============================================================================
-- 2. ROW COUNTS FOR ALL TABLES
-- ============================================================================

SELECT 'DIM_PATIENT' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM DIM_PATIENT
UNION ALL
SELECT 'DIM_TIME', COUNT(*) FROM DIM_TIME
UNION ALL
SELECT 'DIM_CONDITION', COUNT(*) FROM DIM_CONDITION
UNION ALL
SELECT 'DIM_PROVIDER', COUNT(*) FROM DIM_PROVIDER
UNION ALL
SELECT 'DIM_ORGANIZATION', COUNT(*) FROM DIM_ORGANIZATION
UNION ALL
SELECT 'FACT_ENCOUNTERS', COUNT(*) FROM FACT_ENCOUNTERS
ORDER BY TABLE_NAME;

-- ============================================================================
-- 3. SAMPLE DATA - DIMENSIONS
-- ============================================================================

-- Sample patients
SELECT * FROM DIM_PATIENT LIMIT 5;

-- Sample time dimension
SELECT * FROM DIM_TIME 
WHERE full_date >= '2024-01-01' 
LIMIT 10;

-- Sample conditions
SELECT * FROM DIM_CONDITION 
ORDER BY total_patients_with_condition DESC 
LIMIT 10;

-- Sample providers
SELECT * FROM DIM_PROVIDER 
ORDER BY total_encounters DESC 
LIMIT 10;

-- Sample organizations
SELECT * FROM DIM_ORGANIZATION 
ORDER BY total_encounters DESC 
LIMIT 10;

-- ============================================================================
-- 4. SAMPLE DATA - FACT TABLE
-- ============================================================================

SELECT * FROM FACT_ENCOUNTERS LIMIT 10;

-- ============================================================================
-- 5. STAR SCHEMA VALIDATION
-- ============================================================================

-- Verify fact table has data from all dimensions
SELECT 
    COUNT(DISTINCT patient_id) as unique_patients,
    COUNT(DISTINCT provider_id) as unique_providers,
    COUNT(DISTINCT organization_id) as unique_organizations,
    COUNT(DISTINCT encounter_date_key) as unique_dates,
    COUNT(*) as total_encounters
FROM FACT_ENCOUNTERS;

-- ============================================================================
-- 6. EXAMPLE ANALYTICS QUERY
-- ============================================================================

-- Total encounters and costs by age group
SELECT 
    age_group,
    COUNT(encounter_key) as total_encounters,
    SUM(total_cost) as total_cost,
    AVG(patient_out_of_pocket) as avg_patient_cost,
    AVG(payer_coverage_percentage) as avg_insurance_coverage_pct
FROM FACT_ENCOUNTERS
GROUP BY age_group
ORDER BY total_cost DESC;

-- Monthly encounter trends
SELECT 
    encounter_year,
    encounter_quarter,
    encounter_month,
    COUNT(encounter_key) as encounter_count,
    SUM(total_cost) as monthly_revenue,
    AVG(total_cost) as avg_encounter_cost
FROM FACT_ENCOUNTERS
GROUP BY encounter_year, encounter_quarter, encounter_month
ORDER BY encounter_year, encounter_quarter;

-- Top conditions by patient count
SELECT 
    condition_category,
    total_patients_with_condition,
    ROUND(avg_duration_days, 2) as avg_duration_days
FROM DIM_CONDITION
ORDER BY total_patients_with_condition DESC
LIMIT 10;

-- Provider performance
SELECT 
    provider_volume_category,
    COUNT(*) as provider_count,
    AVG(total_encounters) as avg_encounters,
    AVG(avg_encounter_cost) as avg_cost
FROM DIM_PROVIDER
GROUP BY provider_volume_category
ORDER BY avg_encounters DESC;

-- Organization comparison
SELECT 
    organization_size,
    COUNT(*) as org_count,
    AVG(total_encounters) as avg_encounters,
    AVG(avg_payer_coverage_pct) as avg_insurance_coverage
FROM DIM_ORGANIZATION
GROUP BY organization_size
ORDER BY avg_encounters DESC;

-- ============================================================================
-- VERIFICATION COMPLETE! ✅
-- ============================================================================
-- Your star schema is ready for Power BI!
-- ============================================================================

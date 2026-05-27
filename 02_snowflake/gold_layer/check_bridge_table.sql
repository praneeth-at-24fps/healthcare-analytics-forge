-- Quick check: Verify bridge table has data

USE SCHEMA GOLD;

-- Check row count
SELECT COUNT(*) AS total_rows FROM BRIDGE_ENCOUNTER_CONDITIONS;

-- Sample data
SELECT * FROM BRIDGE_ENCOUNTER_CONDITIONS LIMIT 10;

-- Check distribution by condition category
SELECT 
    condition_category,
    COUNT(*) AS encounter_condition_pairs,
    COUNT(DISTINCT encounter_id) AS unique_encounters,
    COUNT(DISTINCT patient_id) AS unique_patients
FROM BRIDGE_ENCOUNTER_CONDITIONS
GROUP BY condition_category
ORDER BY encounter_condition_pairs DESC;

-- Verify it links to fact table
SELECT 
    'Bridge Table' AS source,
    COUNT(DISTINCT encounter_id) AS unique_encounters
FROM BRIDGE_ENCOUNTER_CONDITIONS

UNION ALL

SELECT 
    'Fact Table',
    COUNT(DISTINCT encounter_key)
FROM FACT_ENCOUNTERS;

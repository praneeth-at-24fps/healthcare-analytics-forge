-- Dimension: Condition
-- Purpose: Medical conditions dimension for analytics

WITH conditions AS (
    SELECT * FROM {{ ref('stg_conditions') }}
),

unique_conditions AS (
    SELECT DISTINCT
        condition_code,
        condition_description,
        coding_system
    FROM conditions
),

condition_categories AS (
    SELECT
        condition_code,
        condition_description,
        coding_system,
        
        -- Categorize conditions (you can expand this based on your needs)
        CASE 
            WHEN LOWER(condition_description) LIKE '%diabetes%' THEN 'Diabetes'
            WHEN LOWER(condition_description) LIKE '%hypertension%' OR LOWER(condition_description) LIKE '%blood pressure%' THEN 'Cardiovascular'
            WHEN LOWER(condition_description) LIKE '%cancer%' OR LOWER(condition_description) LIKE '%tumor%' THEN 'Cancer'
            WHEN LOWER(condition_description) LIKE '%asthma%' OR LOWER(condition_description) LIKE '%respiratory%' THEN 'Respiratory'
            WHEN LOWER(condition_description) LIKE '%mental%' OR LOWER(condition_description) LIKE '%depression%' OR LOWER(condition_description) LIKE '%anxiety%' THEN 'Mental Health'
            WHEN LOWER(condition_description) LIKE '%infection%' OR LOWER(condition_description) LIKE '%virus%' THEN 'Infectious Disease'
            WHEN LOWER(condition_description) LIKE '%injury%' OR LOWER(condition_description) LIKE '%fracture%' THEN 'Injury/Trauma'
            ELSE 'Other'
        END AS condition_category,
        
        -- Severity classification (basic example)
        CASE 
            WHEN LOWER(condition_description) LIKE '%acute%' THEN 'Acute'
            WHEN LOWER(condition_description) LIKE '%chronic%' THEN 'Chronic'
            ELSE 'Unspecified'
        END AS condition_severity,
        
        -- Generate surrogate key
        MD5(CONCAT(condition_code, '|', coding_system)) AS condition_key
        
    FROM unique_conditions
),

condition_stats AS (
    SELECT
        c.condition_key,
        c.condition_code,
        c.condition_description,
        c.coding_system,
        c.condition_category,
        c.condition_severity,
        
        -- Add statistics from staging
        COUNT(DISTINCT s.patient_id) AS total_patients_with_condition,
        AVG(s.condition_duration_days) AS avg_duration_days,
        
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM condition_categories c
    LEFT JOIN conditions s 
        ON c.condition_code = s.condition_code 
        AND c.coding_system = s.coding_system
    GROUP BY 
        c.condition_key,
        c.condition_code,
        c.condition_description,
        c.coding_system,
        c.condition_category,
        c.condition_severity
)

SELECT * FROM condition_stats

-- Bridge Table: Encounter-Condition Relationship
-- Purpose: Links encounters to conditions (many-to-many)
-- Grain: One row per encounter-condition pair
-- Note: Links ALL conditions for a patient to ALL encounters for that patient

WITH encounters AS (
    SELECT 
        encounter_id,
        patient_id,
        encounter_date
    FROM {{ ref('stg_encounters') }}
),

conditions AS (
    SELECT 
        condition_key,
        patient_id,
        condition_code,
        condition_description,
        condition_start_date,
        condition_stop_date
    FROM {{ ref('stg_conditions') }}
),

-- Simple join: link all conditions to all encounters for the same patient
encounter_conditions AS (
    SELECT
        e.encounter_id,
        e.patient_id,
        e.encounter_date,
        
        -- Condition details
        c.condition_key,
        c.condition_code,
        c.condition_description,
        c.condition_start_date,
        c.condition_stop_date,
        
        -- Categorize from condition description
        CASE 
            WHEN LOWER(c.condition_description) LIKE '%diabetes%' THEN 'Diabetes'
            WHEN LOWER(c.condition_description) LIKE '%hypertension%' OR LOWER(c.condition_description) LIKE '%blood pressure%' THEN 'Cardiovascular'
            WHEN LOWER(c.condition_description) LIKE '%cancer%' OR LOWER(c.condition_description) LIKE '%tumor%' THEN 'Cancer'
            WHEN LOWER(c.condition_description) LIKE '%asthma%' OR LOWER(c.condition_description) LIKE '%respiratory%' THEN 'Respiratory'
            WHEN LOWER(c.condition_description) LIKE '%mental%' OR LOWER(c.condition_description) LIKE '%depression%' OR LOWER(c.condition_description) LIKE '%anxiety%' THEN 'Mental Health'
            WHEN LOWER(c.condition_description) LIKE '%infection%' OR LOWER(c.condition_description) LIKE '%virus%' THEN 'Infectious Disease'
            WHEN LOWER(c.condition_description) LIKE '%injury%' OR LOWER(c.condition_description) LIKE '%fracture%' THEN 'Injury/Trauma'
            ELSE 'Other'
        END AS condition_category,
        
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM encounters e
    INNER JOIN conditions c 
        ON e.patient_id = c.patient_id
)

SELECT * FROM encounter_conditions

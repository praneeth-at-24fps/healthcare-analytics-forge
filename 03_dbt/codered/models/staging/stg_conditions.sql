-- Staging model for conditions
-- Purpose: Clean and standardize medical conditions data from Bronze layer

WITH source AS (
    SELECT * FROM {{ source('bronze', 'bronze_conditions') }}
),

cleaned AS (
    SELECT
        -- Generate surrogate key for condition
        MD5(CONCAT(PATIENT, '|', STARTT, '|', CODE)) AS condition_key,
        
        -- Identifiers
        PATIENT AS patient_id,
        SYSTEM AS coding_system,
        CODE AS condition_code,
        DESCRIPTION AS condition_description,
        
        -- Dates
        STARTT AS condition_start_date,
        STOPP AS condition_stop_date,
        
        -- Calculated fields
        CASE 
            WHEN STOPP IS NOT NULL THEN TRUE 
            ELSE FALSE 
        END AS is_resolved,
        
        CASE 
            WHEN STOPP IS NOT NULL 
            THEN DATEDIFF(day, STARTT, STOPP)
            ELSE DATEDIFF(day, STARTT, CURRENT_DATE())
        END AS condition_duration_days,
        
        -- Metadata
        LOADED_AT AS source_loaded_at,
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM source
)

SELECT * FROM cleaned

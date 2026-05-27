-- Staging model for encounters
-- Purpose: Clean and standardize encounter data from Bronze layer

WITH source AS (
    SELECT * FROM {{ source('bronze', 'bronze_encounters') }}
),

cleaned AS (
    SELECT
        -- Identifiers
        ID AS encounter_id,
        PATIENT AS patient_id,
        ORGANIZATION AS organization_id,
        PROVIDER AS provider_id,
        PAYER AS payer_id,
        
        -- Encounter Details
        ENCOUNTERCLASS AS encounter_class,
        CODE AS encounter_code,
        DESCRIPTION AS encounter_description,
        REASONCODE AS reason_code,
        REASONDESCRIPTION AS reason_description,
        
        -- Dates
        STARTT AS encounter_start_datetime,
        STOPP AS encounter_stop_datetime,
        DATE(STARTT) AS encounter_date,
        
        -- Calculate duration
        CASE 
            WHEN STOPP IS NOT NULL 
            THEN DATEDIFF(minute, STARTT, STOPP)
            ELSE NULL
        END AS encounter_duration_minutes,
        
        -- Financial
        BASE_ENCOUNTER_COST AS base_cost,
        TOTAL_CLAIM_COST AS total_cost,
        PAYER_COVERAGE AS payer_coverage,
        (TOTAL_CLAIM_COST - PAYER_COVERAGE) AS patient_out_of_pocket,
        
        -- Metadata
        LOADED_AT AS source_loaded_at,
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM source
)

SELECT * FROM cleaned

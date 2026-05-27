-- Dimension: Provider
-- Purpose: Healthcare provider dimension for analytics

WITH encounters AS (
    SELECT * FROM {{ ref('stg_encounters') }}
),

unique_providers AS (
    SELECT DISTINCT
        provider_id
    FROM encounters
    WHERE provider_id IS NOT NULL
),

provider_stats AS (
    SELECT
        p.provider_id,
        
        -- Statistics about this provider
        COUNT(DISTINCT e.encounter_id) AS total_encounters,
        COUNT(DISTINCT e.patient_id) AS total_unique_patients,
        
        -- Financial metrics
        SUM(e.total_cost) AS total_revenue,
        AVG(e.total_cost) AS avg_encounter_cost,
        SUM(e.patient_out_of_pocket) AS total_patient_payments,
        
        -- Encounter type distribution
        COUNT(DISTINCT e.encounter_class) AS encounter_types_count,
        
        -- Most common encounter type for this provider
        MODE(e.encounter_class) AS most_common_encounter_type,
        
        -- Time metrics
        MIN(e.encounter_date) AS first_encounter_date,
        MAX(e.encounter_date) AS last_encounter_date,
        DATEDIFF(day, MIN(e.encounter_date), MAX(e.encounter_date)) AS days_active,
        
        -- Provider classification based on volume
        CASE 
            WHEN COUNT(DISTINCT e.encounter_id) >= 100 THEN 'High Volume'
            WHEN COUNT(DISTINCT e.encounter_id) >= 50 THEN 'Medium Volume'
            WHEN COUNT(DISTINCT e.encounter_id) >= 10 THEN 'Low Volume'
            ELSE 'Very Low Volume'
        END AS provider_volume_category,
        
        -- Provider classification based on cost
        CASE 
            WHEN AVG(e.total_cost) >= 1000 THEN 'High Cost'
            WHEN AVG(e.total_cost) >= 500 THEN 'Medium Cost'
            ELSE 'Low Cost'
        END AS provider_cost_category,
        
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM unique_providers p
    LEFT JOIN encounters e ON p.provider_id = e.provider_id
    GROUP BY p.provider_id
)

SELECT * FROM provider_stats

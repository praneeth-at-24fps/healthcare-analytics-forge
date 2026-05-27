-- Dimension: Organization
-- Purpose: Healthcare organization dimension for analytics

WITH encounters AS (
    SELECT * FROM {{ ref('stg_encounters') }}
),

unique_organizations AS (
    SELECT DISTINCT
        organization_id
    FROM encounters
    WHERE organization_id IS NOT NULL
),

organization_stats AS (
    SELECT
        o.organization_id,
        
        -- Statistics about this organization
        COUNT(DISTINCT e.encounter_id) AS total_encounters,
        COUNT(DISTINCT e.patient_id) AS total_unique_patients,
        COUNT(DISTINCT e.provider_id) AS total_providers,
        
        -- Financial metrics
        SUM(e.total_cost) AS total_revenue,
        AVG(e.total_cost) AS avg_encounter_cost,
        SUM(e.payer_coverage) AS total_insurance_payments,
        SUM(e.patient_out_of_pocket) AS total_patient_payments,
        
        -- Calculate payer coverage rate
        CASE 
            WHEN SUM(e.total_cost) > 0 
            THEN (SUM(e.payer_coverage) / SUM(e.total_cost)) * 100
            ELSE 0
        END AS avg_payer_coverage_pct,
        
        -- Encounter type distribution
        COUNT(DISTINCT e.encounter_class) AS encounter_types_offered,
        MODE(e.encounter_class) AS most_common_encounter_type,
        
        -- Time metrics
        MIN(e.encounter_date) AS first_encounter_date,
        MAX(e.encounter_date) AS last_encounter_date,
        DATEDIFF(day, MIN(e.encounter_date), MAX(e.encounter_date)) AS days_in_operation,
        
        -- Organization size classification
        CASE 
            WHEN COUNT(DISTINCT e.encounter_id) >= 500 THEN 'Large Hospital'
            WHEN COUNT(DISTINCT e.encounter_id) >= 200 THEN 'Medium Hospital'
            WHEN COUNT(DISTINCT e.encounter_id) >= 50 THEN 'Small Clinic'
            ELSE 'Very Small Clinic'
        END AS organization_size,
        
        -- Organization efficiency (encounters per provider)
        CASE 
            WHEN COUNT(DISTINCT e.provider_id) > 0 
            THEN COUNT(DISTINCT e.encounter_id)::FLOAT / COUNT(DISTINCT e.provider_id)
            ELSE 0
        END AS encounters_per_provider,
        
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM unique_organizations o
    LEFT JOIN encounters e ON o.organization_id = e.organization_id
    GROUP BY o.organization_id
)

SELECT * FROM organization_stats

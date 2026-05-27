-- Fact: Encounters
-- Purpose: Fact table for healthcare encounters with metrics
-- Grain: One row per encounter

WITH encounters AS (
    SELECT * FROM {{ ref('stg_encounters') }}
),

patients AS (
    SELECT * FROM {{ ref('dim_patient') }}
),

time_dim AS (
    SELECT * FROM {{ ref('dim_time') }}
),

final AS (
    SELECT
        -- Surrogate Key
        e.encounter_id AS encounter_key,
        
        -- Foreign Keys (Dimension References)
        e.patient_id,
        e.provider_id,
        e.organization_id,
        e.payer_id,
        t.date_key AS encounter_date_key,
        
        -- Degenerate Dimensions (attributes stored in fact)
        e.encounter_class,
        e.encounter_code,
        e.encounter_description,
        e.reason_code,
        e.reason_description,
        
        -- Time attributes
        e.encounter_date,
        e.encounter_start_datetime,
        e.encounter_stop_datetime,
        t.year AS encounter_year,
        t.quarter AS encounter_quarter,
        t.month_name AS encounter_month,
        t.day_of_week_name AS encounter_day_of_week,
        t.is_weekend AS is_weekend_encounter,
        
        -- Patient demographics (denormalized for performance)
        p.age_group,
        p.age_years,
        p.gender,
        p.race,
        p.ethnicity,
        p.income_bracket,
        p.county,
        
        -- Metrics (Measures)
        e.base_cost,
        e.total_cost,
        e.payer_coverage,
        e.patient_out_of_pocket,
        e.encounter_duration_minutes,
        
        -- Calculated Metrics
        CASE 
            WHEN e.total_cost > 0 
            THEN (e.payer_coverage / e.total_cost) * 100 
            ELSE 0 
        END AS payer_coverage_percentage,
        
        CASE 
            WHEN e.total_cost > 0 
            THEN (e.patient_out_of_pocket / e.total_cost) * 100 
            ELSE 0 
        END AS patient_responsibility_percentage,
        
        -- Encounter type flags
        CASE WHEN e.encounter_class = 'ambulatory' THEN 1 ELSE 0 END AS is_ambulatory,
        CASE WHEN e.encounter_class = 'emergency' THEN 1 ELSE 0 END AS is_emergency,
        CASE WHEN e.encounter_class = 'inpatient' THEN 1 ELSE 0 END AS is_inpatient,
        CASE WHEN e.encounter_class = 'wellness' THEN 1 ELSE 0 END AS is_wellness,
        
        -- Cost categories
        CASE 
            WHEN e.total_cost >= 5000 THEN 'Very High Cost (>$5K)'
            WHEN e.total_cost >= 1000 THEN 'High Cost ($1K-$5K)'
            WHEN e.total_cost >= 500 THEN 'Medium Cost ($500-$1K)'
            WHEN e.total_cost >= 100 THEN 'Low Cost ($100-$500)'
            ELSE 'Very Low Cost (<$100)'
        END AS cost_category,
        
        -- Metadata
        e.dbt_updated_at
        
    FROM encounters e
    LEFT JOIN patients p ON e.patient_id = p.patient_id
    LEFT JOIN time_dim t ON e.encounter_date = t.full_date
)

SELECT * FROM final

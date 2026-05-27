-- Dimension: Patient
-- Purpose: Patient dimension table for star schema

WITH patients AS (
    SELECT * FROM {{ ref('stg_patients') }}
),

final AS (
    SELECT
        patient_id,
        
        -- Demographics
        gender,
        race,
        ethnicity,
        marital_status,
        
        -- Age grouping
        age_years,
        CASE 
            WHEN age_years < 18 THEN 'Child (0-17)'
            WHEN age_years < 35 THEN 'Young Adult (18-34)'
            WHEN age_years < 50 THEN 'Adult (35-49)'
            WHEN age_years < 65 THEN 'Middle Age (50-64)'
            ELSE 'Senior (65+)'
        END AS age_group,
        
        -- Location
        county,
        fips_code,
        latitude,
        longitude,
        
        -- Financial
        annual_income,
        total_healthcare_expenses,
        total_healthcare_coverage,
        
        -- Income bracket
        CASE 
            WHEN annual_income < 25000 THEN 'Low Income (<$25K)'
            WHEN annual_income < 50000 THEN 'Lower Middle ($25K-$50K)'
            WHEN annual_income < 75000 THEN 'Middle ($50K-$75K)'
            WHEN annual_income < 100000 THEN 'Upper Middle ($75K-$100K)'
            ELSE 'High Income ($100K+)'
        END AS income_bracket,
        
        -- Status
        is_deceased,
        birth_date,
        death_date,
        
        -- Metadata
        dbt_updated_at
        
    FROM patients
)

SELECT * FROM final

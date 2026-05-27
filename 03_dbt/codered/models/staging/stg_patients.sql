-- Staging model for patients
-- Purpose: Clean and standardize patient data from Bronze layer

WITH source AS (
    SELECT * FROM {{ source('bronze', 'bronze_patients') }}
),

cleaned AS (
    SELECT
        -- Identifiers
        ID AS patient_id,
        SSN AS ssn,
        DRIVERS AS drivers_license,
        PASSPORT AS passport_number,
        
        -- Demographics
        PREFIX AS name_prefix,
        MIDDLE AS middle_name,
        SUFFIX AS name_suffix,
        MAIDEN AS maiden_name,
        MARITAL AS marital_status,
        RACE,
        ETHNICITY,
        GENDER,
        
        -- Dates
        BIRTHDATE AS birth_date,
        DEATHDATE AS death_date,
        CASE 
            WHEN DEATHDATE IS NOT NULL THEN TRUE 
            ELSE FALSE 
        END AS is_deceased,
        
        -- Calculate age
        CASE 
            WHEN DEATHDATE IS NOT NULL 
            THEN DATEDIFF(year, BIRTHDATE, DEATHDATE)
            ELSE DATEDIFF(year, BIRTHDATE, CURRENT_DATE())
        END AS age_years,
        
        -- Location
        BIRTHPLACE AS birth_place,
        COUNTY,
        FIPS AS fips_code,
        LAT AS latitude,
        LON AS longitude,
        
        -- Financial
        HEALTHCARE_EXPENSES AS total_healthcare_expenses,
        HEALTHCARE_COVERAGE AS total_healthcare_coverage,
        INCOME AS annual_income,
        
        -- Metadata
        LOADED_AT AS source_loaded_at,
        CURRENT_TIMESTAMP() AS dbt_updated_at
        
    FROM source
)

SELECT * FROM cleaned

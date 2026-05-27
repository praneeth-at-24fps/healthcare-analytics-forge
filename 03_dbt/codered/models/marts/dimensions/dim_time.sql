-- Dimension: Time
-- Purpose: Date dimension for time-based analysis

WITH date_spine AS (
    -- Generate dates from 2010 to 2030 (covers all possible encounter dates)
    SELECT 
        DATEADD(day, SEQ4(), '2010-01-01'::DATE) AS date_day
    FROM TABLE(GENERATOR(ROWCOUNT => 7305))  -- 20 years of dates
),

date_details AS (
    SELECT
        date_day AS full_date,
        
        -- Date key (YYYYMMDD format for easy sorting)
        TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,
        
        -- Year attributes
        YEAR(date_day) AS year,
        
        -- Quarter attributes
        QUARTER(date_day) AS quarter,
        'Q' || QUARTER(date_day) AS quarter_name,
        YEAR(date_day) || '-Q' || QUARTER(date_day) AS year_quarter,
        
        -- Month attributes
        MONTH(date_day) AS month_number,
        MONTHNAME(date_day) AS month_name,
        TO_CHAR(date_day, 'YYYY-MM') AS year_month,
        
        -- Week attributes
        WEEK(date_day) AS week_of_year,
        WEEKOFYEAR(date_day) AS iso_week,
        
        -- Day attributes
        DAY(date_day) AS day_of_month,
        DAYOFWEEK(date_day) AS day_of_week_number,
        DAYNAME(date_day) AS day_of_week_name,
        DAYOFYEAR(date_day) AS day_of_year,
        
        -- Boolean flags
        CASE WHEN DAYOFWEEK(date_day) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend,
        CASE WHEN DAYOFWEEK(date_day) NOT IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekday,
        
        -- Fiscal year (assuming fiscal year starts in July)
        CASE 
            WHEN MONTH(date_day) >= 7 THEN YEAR(date_day) + 1
            ELSE YEAR(date_day)
        END AS fiscal_year,
        
        -- Relative dates
        CASE WHEN date_day = CURRENT_DATE() THEN TRUE ELSE FALSE END AS is_today,
        CASE WHEN date_day = DATEADD(day, -1, CURRENT_DATE()) THEN TRUE ELSE FALSE END AS is_yesterday,
        CASE WHEN YEAR(date_day) = YEAR(CURRENT_DATE()) THEN TRUE ELSE FALSE END AS is_current_year,
        CASE WHEN YEAR(date_day) = YEAR(CURRENT_DATE()) - 1 THEN TRUE ELSE FALSE END AS is_last_year
        
    FROM date_spine
)

SELECT * FROM date_details

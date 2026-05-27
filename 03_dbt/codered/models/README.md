# 🌟 Complete Star Schema - Healthcare Analytics

## 📊 Your Star Schema

```
                    dim_time
                       |
                       |
    dim_organization --+-- dim_provider
                       |
                       |
         dim_patient --+-- FACT_ENCOUNTERS
                       |
                       |
                  dim_condition
```

---

## 📁 **Dimension Tables (5 total)**

### 1. **dim_patient** ✅
**Grain:** One row per patient

**Key Attributes:**
- Demographics: gender, race, ethnicity, marital_status
- Age: age_years, age_group (Child, Young Adult, Adult, Middle Age, Senior)
- Financial: annual_income, income_bracket (5 categories)
- Location: county, fips_code, latitude, longitude
- Status: is_deceased, birth_date, death_date

**Use Cases:**
- Patient demographics analysis
- Age group comparisons
- Income-based analysis
- Geographic analysis

---

### 2. **dim_time** ✅
**Grain:** One row per date

**Key Attributes:**
- Date: full_date, date_key (YYYYMMDD)
- Year: year, fiscal_year
- Quarter: quarter, quarter_name, year_quarter
- Month: month_number, month_name, year_month
- Week: week_of_year, iso_week
- Day: day_of_month, day_of_week_name, day_of_year
- Flags: is_weekend, is_weekday, is_today, is_current_year

**Use Cases:**
- Time series analysis
- Trend analysis
- Seasonality detection
- Year-over-year comparisons

---

### 3. **dim_condition** ✅
**Grain:** One row per unique condition

**Key Attributes:**
- Identifiers: condition_key, condition_code, coding_system
- Description: condition_description
- Categories: condition_category (Diabetes, Cardiovascular, Cancer, etc.)
- Severity: condition_severity (Acute, Chronic, Unspecified)
- Stats: total_patients_with_condition, avg_duration_days

**Use Cases:**
- Condition prevalence analysis
- Category-based reporting
- Chronic vs acute analysis

---

### 4. **dim_provider** ✅
**Grain:** One row per provider

**Key Attributes:**
- Identifiers: provider_id
- Volume: total_encounters, total_unique_patients
- Financial: total_revenue, avg_encounter_cost
- Classification: provider_volume_category, provider_cost_category
- Activity: first_encounter_date, last_encounter_date, days_active
- Specialization: most_common_encounter_type

**Use Cases:**
- Provider performance analysis
- High/low volume provider identification
- Cost efficiency analysis

---

### 5. **dim_organization** ✅
**Grain:** One row per organization (hospital/clinic)

**Key Attributes:**
- Identifiers: organization_id
- Volume: total_encounters, total_unique_patients, total_providers
- Financial: total_revenue, avg_encounter_cost, avg_payer_coverage_pct
- Classification: organization_size (Large Hospital, Medium Hospital, etc.)
- Efficiency: encounters_per_provider
- Activity: days_in_operation, most_common_encounter_type

**Use Cases:**
- Hospital/clinic comparisons
- Organizational efficiency analysis
- Revenue analysis by facility

---

## 🎯 **Fact Table**

### **fact_encounters** ✅
**Grain:** One row per healthcare encounter

**Foreign Keys (Dimensions):**
- patient_id → dim_patient
- provider_id → dim_provider
- organization_id → dim_organization
- payer_id (no dimension yet)
- encounter_date_key → dim_time

**Metrics (Measures):**
- Financial: base_cost, total_cost, payer_coverage, patient_out_of_pocket
- Time: encounter_duration_minutes
- Calculated: payer_coverage_percentage, patient_responsibility_percentage

**Degenerate Dimensions:**
- encounter_class, encounter_code, encounter_description
- reason_code, reason_description

**Denormalized Attributes (for performance):**
- Patient: age_group, age_years, gender, race, ethnicity, income_bracket, county
- Time: encounter_year, quarter, month, day_of_week, is_weekend

**Flags:**
- is_ambulatory, is_emergency, is_inpatient, is_wellness

**Categories:**
- cost_category (Very High, High, Medium, Low, Very Low)

---

## 🚀 **Build Your Star Schema**

### **Run All Marts Models:**
```powershell
dbt run --models marts
```

This will create:
- `GOLD.DIM_PATIENT`
- `GOLD.DIM_TIME`
- `GOLD.DIM_CONDITION`
- `GOLD.DIM_PROVIDER`
- `GOLD.DIM_ORGANIZATION`
- `GOLD.FACT_ENCOUNTERS`

---

## 📊 **Example Analytics Queries**

### **1. Total Encounters and Costs by Age Group**
```sql
SELECT 
    age_group,
    COUNT(encounter_key) as total_encounters,
    SUM(total_cost) as total_cost,
    AVG(patient_out_of_pocket) as avg_patient_cost
FROM gold.fact_encounters
GROUP BY age_group
ORDER BY total_cost DESC;
```

### **2. Monthly Encounter Trends**
```sql
SELECT 
    t.year_month,
    COUNT(f.encounter_key) as encounter_count,
    SUM(f.total_cost) as monthly_revenue
FROM gold.fact_encounters f
JOIN gold.dim_time t ON f.encounter_date_key = t.date_key
GROUP BY t.year_month
ORDER BY t.year_month;
```

### **3. Top Conditions by Patient Count**
```sql
SELECT 
    condition_category,
    total_patients_with_condition,
    avg_duration_days
FROM gold.dim_condition
ORDER BY total_patients_with_condition DESC
LIMIT 10;
```

### **4. Provider Performance**
```sql
SELECT 
    provider_id,
    provider_volume_category,
    total_encounters,
    total_revenue,
    avg_encounter_cost
FROM gold.dim_provider
ORDER BY total_revenue DESC
LIMIT 10;
```

### **5. Organization Comparison**
```sql
SELECT 
    organization_size,
    COUNT(*) as org_count,
    AVG(total_encounters) as avg_encounters,
    AVG(avg_payer_coverage_pct) as avg_insurance_coverage
FROM gold.dim_organization
GROUP BY organization_size;
```

---

## ✅ **Next Steps**

1. **Run the models:**
   ```powershell
   dbt run --models marts
   ```

2. **Test the models:**
   ```powershell
   dbt test
   ```

3. **Generate documentation:**
   ```powershell
   dbt docs generate
   dbt docs serve
   ```

4. **Verify in Snowflake:**
   ```sql
   USE SCHEMA GOLD;
   SHOW TABLES;
   SELECT * FROM DIM_PATIENT LIMIT 10;
   SELECT * FROM FACT_ENCOUNTERS LIMIT 10;
   ```

---

**Your complete star schema is ready to build!** 🎉

# 🚀 dbt Commands - Quick Reference

## 📍 Current Location
```powershell
cd d:\forge\healthcare-analytics\03_dbt\codered
```

## ✅ What's Been Created

### Staging Models (Silver Layer - Views)
- `stg_patients.sql` - Cleaned patient data
- `stg_conditions.sql` - Cleaned conditions data
- `stg_encounters.sql` - Cleaned encounters data

### Marts Models (Gold Layer - Tables)
**Dimensions:**
- `dim_patient.sql` - Patient dimension with age groups & income brackets

**Facts:**
- `fact_encounters.sql` - Encounter facts with metrics

---

## 🎯 Next Steps

### Step 1: Test Connection
```powershell
dbt debug
```
**Expected:** All checks pass ✅

### Step 2: Run Staging Models
```powershell
dbt run --models staging
```
**This will create:**
- `SILVER.STG_PATIENTS` (view)
- `SILVER.STG_CONDITIONS` (view)
- `SILVER.STG_ENCOUNTERS` (view)

### Step 3: Run Marts Models
```powershell
dbt run --models marts
```
**This will create:**
- `GOLD.DIM_PATIENT` (table)
- `GOLD.FACT_ENCOUNTERS` (table)

### Step 4: Run Everything
```powershell
dbt run
```

### Step 5: Test Data Quality
```powershell
dbt test
```

---

## 📊 Useful Commands

```powershell
# Run specific model
dbt run --models stg_patients

# Run model and all downstream models
dbt run --models stg_patients+

# Run model and all upstream models
dbt run --models +fact_encounters

# Run with full refresh (rebuild from scratch)
dbt run --full-refresh

# Compile without running
dbt compile

# Generate documentation
dbt docs generate

# Serve documentation (opens in browser)
dbt docs serve

# Clean compiled files
dbt clean
```

---

## 🔍 Check Your Work

After running models, check Snowflake:

```sql
-- Check Silver layer
USE SCHEMA SILVER;
SHOW VIEWS;
SELECT * FROM STG_PATIENTS LIMIT 10;

-- Check Gold layer
USE SCHEMA GOLD;
SHOW TABLES;
SELECT * FROM DIM_PATIENT LIMIT 10;
SELECT * FROM FACT_ENCOUNTERS LIMIT 10;
```

---

## 🆘 Troubleshooting

### Error: "Profile not found"
**Fix:** Make sure `profiles.yml` is in `C:\Users\<username>\.dbt\`

### Error: "Database/schema not found"
**Fix:** Make sure SILVER and GOLD schemas exist in Snowflake

### Error: "Column not found: START"
**Fix:** We're using STARTT and STOPP (already updated in models!)

### Error: "Compilation error"
**Fix:** Check SQL syntax in the model file

---

## 💪 Your Task

1. **Run `dbt debug`** - Make sure connection works
2. **Run `dbt run --models staging`** - Build Silver layer
3. **Check Snowflake** - Verify views were created
4. **Run `dbt run --models marts`** - Build Gold layer
5. **Check Snowflake** - Verify tables were created
6. **Run `dbt test`** - Run data quality tests
7. **Come back and tell me the results!** 🎉

---

**Ready? Start with `dbt debug`!** 🚀

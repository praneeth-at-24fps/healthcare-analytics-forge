# 📘 Phase 3: dbt Transformations

## 🎯 Phase Overview
Transform your Bronze layer data into a clean, analytics-ready star schema using dbt (data build tool).

## 🏗️ Architecture

```
Bronze Layer (Raw Data)
    ↓
Silver Layer (Cleaned & Enriched)
    - stg_patients
    - stg_conditions
    - stg_encounters
    ↓
Gold Layer (Star Schema)
    - fact_encounters (Fact Table)
    - dim_patient (Dimension)
    - dim_condition (Dimension)
    - dim_time (Dimension)
    - dim_provider (Dimension)
```

## 📋 Prerequisites
- [ ] Phase 2 complete (data loaded in Snowflake)
- [ ] Python installed
- [ ] dbt-snowflake installed

---

## 📝 Step-by-Step Guide

### **Step 1: Install dbt**

Open your terminal and run:

```bash
# Install dbt with Snowflake adapter
pip install dbt-core dbt-snowflake

# Verify installation
dbt --version
```

**Expected output:** You should see dbt version info

---

### **Step 2: Initialize dbt Project**

```bash
# Navigate to dbt folder
cd d:\forge\healthcare-analytics\03_dbt

# Initialize dbt project
dbt init healthcare_analytics
```

**When prompted:**
- Database type: `snowflake`
- Account: Your Snowflake account (e.g., `abc12345.us-east-1`)
- User: Your username
- Password: Your password
- Role: `ACCOUNTADMIN`
- Warehouse: `HEALTHCARE_WH`
- Database: `HEALTHCARE_ANALYTICS`
- Schema: `SILVER` (for now)
- Threads: `4`

---

### **Step 3: Test Connection**

```bash
cd healthcare_analytics
dbt debug
```

**Expected result:** All checks should pass ✅

---

### **Step 4: Configure dbt Project**

I've created configuration files for you:
- `dbt_project.yml` - Project settings
- `profiles.yml` - Connection profile

**Your task:**
1. Review the files in `03_dbt/healthcare_analytics/`
2. Update `profiles.yml` with your Snowflake credentials
3. Test connection again with `dbt debug`

---

### **Step 5: Build Silver Layer (Staging Models)**

**What you'll create:**
- `stg_patients.sql` - Clean patient data
- `stg_conditions.sql` - Clean conditions data
- `stg_encounters.sql` - Clean encounters data

**Your task:**
1. Review the SQL files in `models/staging/`
2. Understand what each transformation does
3. Run the models:

```bash
dbt run --models staging
```

**Expected result:** 3 models built successfully

---

### **Step 6: Build Gold Layer (Star Schema)**

**What you'll create:**

**Dimension Tables:**
- `dim_patient.sql` - Patient dimension
- `dim_condition.sql` - Condition dimension
- `dim_time.sql` - Time dimension
- `dim_provider.sql` - Provider dimension

**Fact Table:**
- `fact_encounters.sql` - Encounter facts with metrics

**Your task:**
1. Review the SQL files in `models/marts/`
2. Understand the star schema design
3. Run the models:

```bash
dbt run --models marts
```

**Expected result:** 5 models built successfully

---

### **Step 7: Run All Models**

```bash
# Run everything
dbt run

# Generate documentation
dbt docs generate

# View documentation
dbt docs serve
```

---

### **Step 8: Add Data Quality Tests**

**Your task:**
1. Review `schema.yml` files
2. Understand the tests defined
3. Run tests:

```bash
dbt test
```

**Expected result:** All tests pass ✅

---

## ✅ Phase 3 Checklist

- [ ] dbt installed
- [ ] dbt project initialized
- [ ] Connection tested successfully
- [ ] Silver layer models created
- [ ] Silver layer models run successfully
- [ ] Gold layer models created
- [ ] Gold layer models run successfully
- [ ] All tests pass
- [ ] Documentation generated

---

## 🎓 Understanding the Transformations

### **Silver Layer (Staging)**
- **Purpose**: Clean and standardize raw data
- **Changes**: 
  - Rename columns to consistent format
  - Cast data types properly
  - Handle nulls
  - Add surrogate keys

### **Gold Layer (Star Schema)**
- **Purpose**: Optimize for analytics
- **Design**:
  - **Fact Table**: Measures/metrics (costs, counts)
  - **Dimension Tables**: Descriptive attributes (who, what, when, where)
  - **Benefits**: Fast queries, easy to understand

---

## 💡 dbt Commands Cheat Sheet

```bash
# Run all models
dbt run

# Run specific model
dbt run --models stg_patients

# Run models in a folder
dbt run --models staging

# Test all models
dbt test

# Test specific model
dbt test --models dim_patient

# Generate docs
dbt docs generate

# View docs
dbt docs serve

# Clean compiled files
dbt clean
```

---

## 🆘 Common Issues

### Issue: "dbt command not found"
**Solution:** Make sure dbt is installed: `pip install dbt-core dbt-snowflake`

### Issue: "Connection failed"
**Solution:** Check your `profiles.yml` credentials

### Issue: "Schema not found"
**Solution:** Make sure SILVER and GOLD schemas exist in Snowflake

### Issue: "Model failed to compile"
**Solution:** Check SQL syntax, column names (STARTT/STOPP!)

---

## 🚀 Next Steps

Once Phase 3 is complete:
- **Phase 4**: Build Power BI dashboard

---

## 📞 Need Help?

**Ask me:**
- "How does this transformation work?"
- "Why did this model fail?"
- "Can you explain the star schema?"
- "Help me debug this error"

**Remember: You're building this - I'm guiding!** 💪

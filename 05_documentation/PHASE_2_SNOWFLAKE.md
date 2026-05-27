# 📘 Phase 2: Snowflake Setup & Data Loading

## 🎯 Phase Overview
Load your healthcare CSV data into Snowflake's Bronze layer (raw data storage).

## 📋 Prerequisites
- [ ] Snowflake account (free trial is fine)
- [ ] Your CSV files in `01_data/` folder
- [ ] Basic understanding of SQL

## 🏗️ Architecture

```
CSV Files (Local)
    ↓
Snowflake Bronze Layer (Raw Data)
    - BRONZE_PATIENTS
    - BRONZE_CONDITIONS  
    - BRONZE_ENCOUNTERS
```

---

## 📝 Step-by-Step Guide

### **Step 1: Snowflake Account Setup**

1. **Log into Snowflake** (or create free trial account)
2. **Note your account details:**
   - Account URL: `https://xxxxxxx.snowflakecomputing.com`
   - Username: Your username
   - Password: Your password

---

### **Step 2: Run Initial Setup Script**

**What this does:**
- Creates database: `HEALTHCARE_ANALYTICS`
- Creates schemas: `BRONZE`, `SILVER`, `GOLD`
- Creates warehouse: `HEALTHCARE_WH` (XSMALL)
- Sets up proper permissions

**Your Task:**
1. Open Snowflake Web UI
2. Go to **Worksheets**
3. Open the file: `02_snowflake/setup/01_initial_setup.sql`
4. Copy and paste into Snowflake worksheet
5. **Execute all statements** (run button)

**Expected Result:** Database, schemas, and warehouse created successfully.

---

### **Step 3: Create Bronze Tables**

**What this does:**
- Creates three tables in the BRONZE schema
- Defines columns matching your CSV structure
- Sets up proper data types

**Your Task:**
1. Open the file: `02_snowflake/bronze_layer/01_create_bronze_tables.sql`
2. Copy and paste into Snowflake worksheet
3. **Execute all statements**

**Expected Result:** Three empty tables created:
- `BRONZE.BRONZE_PATIENTS`
- `BRONZE.BRONZE_CONDITIONS`
- `BRONZE.BRONZE_ENCOUNTERS`

---

### **Step 4: Load Data into Snowflake**

You have **TWO OPTIONS** for loading data:

#### **Option A: Snowflake Web UI (Easier)** ⭐ Recommended

1. In Snowflake, go to **Data** → **Databases** → **HEALTHCARE_ANALYTICS** → **BRONZE**
2. For each table:
   - Click on the table name
   - Click **"Load Data"** button
   - Upload the corresponding CSV file
   - Map columns (should auto-detect)
   - Click **"Load"**

**Files to upload:**
- `patients_cleaned.csv` → `BRONZE_PATIENTS`
- `conditions_cleaned.csv` → `BRONZE_CONDITIONS`
- `encounters_cleaned.csv` → `BRONZE_ENCOUNTERS`

#### **Option B: Using Snowflake Stage (Advanced)**

1. Create internal stage
2. Upload files to stage using SnowSQL or Web UI
3. Use COPY INTO command (script provided)

See: `02_snowflake/bronze_layer/02_load_data_from_stage.sql`

---

### **Step 5: Verify Data Load**

**Your Task:**
1. Open the file: `02_snowflake/bronze_layer/03_verify_bronze_data.sql`
2. Run each query to verify:
   - Record counts match your CSV files
   - No unexpected nulls
   - Data looks correct

**Expected Results:**
- BRONZE_PATIENTS: ~XXX rows
- BRONZE_CONDITIONS: ~XXX rows  
- BRONZE_ENCOUNTERS: ~XXX rows

---

## ✅ Phase 2 Checklist

- [ ] Snowflake account set up
- [ ] Database and schemas created
- [ ] Warehouse created
- [ ] Bronze tables created
- [ ] Data loaded into all three tables
- [ ] Data verified with queries
- [ ] Screenshot of successful load (optional)

---

## 🆘 Common Issues & Solutions

### Issue: "Warehouse suspended"
**Solution:** Resume warehouse with:
```sql
ALTER WAREHOUSE HEALTHCARE_WH RESUME;
```

### Issue: "Insufficient privileges"
**Solution:** Make sure you're using ACCOUNTADMIN role:
```sql
USE ROLE ACCOUNTADMIN;
```

### Issue: "CSV parsing error"
**Solution:** Check CSV file encoding (should be UTF-8)

### Issue: "Column mismatch"
**Solution:** Verify CSV headers match table column names exactly

---

## 💡 Tips

- **Start small**: Load one table first, verify, then load others
- **Check row counts**: Compare CSV rows vs Snowflake rows
- **Use SELECT * LIMIT 10**: Quick way to preview data
- **Save your queries**: You'll reference them later
- **Auto-suspend warehouse**: Set to 5 minutes to save credits

---

## 🚀 Next Steps

Once Phase 2 is complete, you'll move to:
- **Phase 3**: dbt transformations (Silver & Gold layers)

---

## 📞 Need Help?

**Stuck? Ask me:**
- "How do I [specific task]?"
- "This error means what?"
- "Can you review my table structure?"

**Remember: You're doing this yourself - I'm just your guide!** 💪

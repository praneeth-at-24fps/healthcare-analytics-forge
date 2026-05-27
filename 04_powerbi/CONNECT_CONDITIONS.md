# 🔗 Connecting DIM_CONDITION via Bridge Table

## ✅ **Bridge Table Created!**

The `BRIDGE_ENCOUNTER_CONDITIONS` table has been created in Snowflake.

**What it does:**
- Links each encounter to its active medical conditions
- Enables many-to-many relationship between encounters and conditions
- One encounter can have multiple conditions
- One condition can appear in multiple encounters

---

## 📊 **Power BI Setup - Step by Step**

### **Step 1: Refresh Power BI** (1 minute)

1. Open **Power BI Desktop**
2. Click **Home** → **Refresh** (or press F5)
3. Wait for refresh to complete
4. You should see a new table: **`BRIDGE_ENCOUNTER_CONDITIONS`**

---

### **Step 2: Create Relationship 1 - FACT to BRIDGE** (30 seconds)

**In Model View:**

1. **Drag** from `FACT_ENCOUNTERS.ENCOUNTER_KEY` 
2. **Drop** onto `BRIDGE_ENCOUNTER_CONDITIONS.ENCOUNTER_ID`

**Settings:**
- **From:** `FACT_ENCOUNTERS[ENCOUNTER_KEY]`
- **To:** `BRIDGE_ENCOUNTER_CONDITIONS[ENCOUNTER_ID]`
- **Cardinality:** One to Many (1:*)
- **Cross filter direction:** Both
- **Make this relationship active:** ✅ Yes

**Click OK**

---

### **Step 3: Create Relationship 2 - BRIDGE to DIM_CONDITION** (30 seconds)

**In Model View:**

1. **Drag** from `BRIDGE_ENCOUNTER_CONDITIONS.CONDITION_KEY`
2. **Drop** onto `DIM_CONDITION.CONDITION_KEY`

**Settings:**
- **From:** `BRIDGE_ENCOUNTER_CONDITIONS[CONDITION_KEY]`
- **To:** `DIM_CONDITION[CONDITION_KEY]`
- **Cardinality:** Many to One (*:1)
- **Cross filter direction:** Both
- **Make this relationship active:** ✅ Yes

**Click OK**

---

## 🌟 **Final Data Model Structure:**

```
                    DIM_TIME
                       |
    DIM_ORGANIZATION --+-- DIM_PROVIDER
                       |
         DIM_PATIENT --+-- FACT_ENCOUNTERS --→ BRIDGE_ENCOUNTER_CONDITIONS --→ DIM_CONDITION
```

---

## 📊 **What You Can Now Analyze:**

### **Example Questions:**

1. **"What's the total cost for diabetes patients?"**
   - Filter: `DIM_CONDITION[CONDITION_CATEGORY] = "Diabetes"`
   - Measure: `SUM(FACT_ENCOUNTERS[TOTAL_COST])`

2. **"How many encounters had cardiovascular conditions?"**
   - Filter: `DIM_CONDITION[CONDITION_CATEGORY] = "Cardiovascular"`
   - Measure: `COUNT(FACT_ENCOUNTERS[ENCOUNTER_KEY])`

3. **"Top 10 most common conditions"**
   - Rows: `DIM_CONDITION[CONDITION_DESCRIPTION]`
   - Values: `COUNT(BRIDGE_ENCOUNTER_CONDITIONS[ENCOUNTER_ID])`

4. **"Condition distribution by age group"**
   - Rows: `FACT_ENCOUNTERS[AGE_GROUP]`
   - Columns: `DIM_CONDITION[CONDITION_CATEGORY]`
   - Values: `COUNT(BRIDGE_ENCOUNTER_CONDITIONS[ENCOUNTER_ID])`

---

## 🎯 **Bridge Table Contents:**

The `BRIDGE_ENCOUNTER_CONDITIONS` table contains:

**Columns:**
- `ENCOUNTER_ID` - Links to FACT_ENCOUNTERS
- `PATIENT_ID` - Patient identifier
- `CONDITION_KEY` - Links to DIM_CONDITION
- `CONDITION_CODE` - Medical code
- `CONDITION_DESCRIPTION` - Condition name
- `WAS_ACTIVE_DURING_ENCOUNTER` - Boolean flag
- `DAYS_SINCE_CONDITION_START` - Duration metric
- `CONDITION_CATEGORY` - Category (Diabetes, Cardiovascular, etc.)
- `CONDITION_SEVERITY` - Acute/Chronic/Unspecified

**Grain:** One row per encounter-condition pair (only active conditions)

---

## ✅ **Verification:**

After creating the relationships, verify:

1. **Check Model View:**
   - You should see lines connecting:
     - FACT_ENCOUNTERS → BRIDGE_ENCOUNTER_CONDITIONS
     - BRIDGE_ENCOUNTER_CONDITIONS → DIM_CONDITION

2. **Test with a Visual:**
   - Create a table visual
   - Add: `DIM_CONDITION[CONDITION_CATEGORY]`
   - Add: `COUNT(FACT_ENCOUNTERS[ENCOUNTER_KEY])`
   - You should see encounter counts by condition category

---

## 🚀 **Next Steps:**

Once the relationships are created:
1. ✅ All dimensions connected to fact table
2. ✅ Ready to create DAX measures
3. ✅ Ready to build dashboard visualizations

---

**Go ahead and:**
1. Refresh Power BI
2. Create the two relationships
3. Test with a simple visual

**Let me know when it's done!** 🎉

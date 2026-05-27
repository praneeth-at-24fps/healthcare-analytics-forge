# 🏥 Healthcare Analytics Pipeline

## Project Overview
An end-to-end data analytics pipeline for ICU healthcare data, following modern data engineering best practices.

## 📊 Data Sources
- **Patients**: Demographics, location, expenses, coverage
- **Conditions**: Medical conditions with SNOMED codes
- **Encounters**: Healthcare visits, procedures, costs

## 🏗️ Project Architecture

```
Raw Data (CSV) 
    ↓
Snowflake (Bronze Layer - Raw data)
    ↓
dbt Transformations (Silver Layer - Cleaned & Enriched)
    ↓
dbt Transformations (Gold Layer - Star Schema)
    ↓
Power BI Dashboard (Analytics & Insights)
```

## 📁 Project Structure

```
healthcare-analytics/
├── 01_data/                    # Raw CSV files
│   ├── patients_cleaned.csv
│   ├── conditions_cleaned.csv
│   └── encounters_cleaned.csv
│
├── 02_snowflake/              # Snowflake setup scripts
│   ├── setup/                 # Initial setup
│   └── bronze_layer/          # Bronze table creation
│
├── 03_dbt/                    # dbt transformations
│   └── healthcare_analytics/  # dbt project
│       ├── models/
│       │   ├── staging/       # Silver layer
│       │   └── marts/         # Gold layer (star schema)
│       └── dbt_project.yml
│
├── 04_powerbi/                # Power BI files & guides
│   └── healthcare_dashboard.pbix
│
└── 05_documentation/          # Guides and documentation
    ├── PHASE_1_SETUP.md
    ├── PHASE_2_SNOWFLAKE.md
    ├── PHASE_3_DBT.md
    └── PHASE_4_POWERBI.md
```

## 🎯 Project Phases

### **Phase 1: Project Setup** ✅
- [x] Create project structure
- [x] Organize data files
- [x] Create documentation framework

### **Phase 2: Snowflake Setup** ⏳ CURRENT
- [ ] Set up Snowflake account
- [ ] Create database, schema, warehouse
- [ ] Create Bronze layer tables
- [ ] Load CSV data into Snowflake
- [ ] Verify data load

### **Phase 3: dbt Transformations**
- [ ] Set up dbt project
- [ ] Build Silver layer (staging models)
- [ ] Build Gold layer (star schema)
  - [ ] Fact table: encounters/procedures
  - [ ] Dimension tables: patients, conditions, time, providers
- [ ] Add data quality tests

### **Phase 4: Power BI Dashboard**
- [ ] Connect Power BI to Snowflake
- [ ] Build data model
- [ ] Create visualizations
- [ ] Design interactive dashboard

## 🎓 Learning Goals
- Understand modern data pipeline architecture
- Practice SQL and dbt transformations
- Learn dimensional modeling (star schema)
- Build professional analytics dashboards

## 📚 Resources
- Your BoxOffice CARTEL project (reference)
- Snowflake documentation
- dbt documentation
- Power BI documentation

---

**Current Status**: Phase 1 - Project Setup
**Next Step**: Explore the data and create initial documentation

# 🔐 Snowflake Connection Details

## 📝 Fill in Your Details

```
Account URL: https://________.snowflakecomputing.com
Username: __________
Password: __________
Role: ACCOUNTADMIN
```

## 🏗️ Resources Created

### Database
- **Name**: `HEALTHCARE_ANALYTICS`

### Schemas
- **BRONZE**: Raw data from CSV files
- **SILVER**: Cleaned and enriched data (Phase 3)
- **GOLD**: Star schema for analytics (Phase 3)

### Warehouse
- **Name**: `HEALTHCARE_WH`
- **Size**: XSMALL
- **Auto-suspend**: 5 minutes
- **Auto-resume**: Enabled

### Tables (Bronze Layer)
- `BRONZE.BRONZE_PATIENTS`
- `BRONZE.BRONZE_CONDITIONS`
- `BRONZE.BRONZE_ENCOUNTERS`

## 🔗 Quick Connect Commands

```sql
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE HEALTHCARE_WH;
USE DATABASE HEALTHCARE_ANALYTICS;
USE SCHEMA BRONZE;
```

## 💰 Cost Management Tips

1. **Auto-suspend**: Warehouse suspends after 5 min of inactivity
2. **XSMALL warehouse**: Cheapest option, perfect for learning
3. **Monitor usage**: Check Snowflake UI → Admin → Usage
4. **Free trial**: 400 credits (plenty for this project)

## 🆘 Troubleshooting

### Warehouse suspended?
```sql
ALTER WAREHOUSE HEALTHCARE_WH RESUME;
```

### Wrong role?
```sql
USE ROLE ACCOUNTADMIN;
```

### Can't see tables?
```sql
USE SCHEMA BRONZE;
SHOW TABLES;
```

---

**⚠️ IMPORTANT**: Keep your credentials secure! Don't commit this file to GitHub.

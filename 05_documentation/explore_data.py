"""
Healthcare Data Exploration Script
This script helps you understand your healthcare datasets
"""

import pandas as pd
import os

# File paths
DATA_DIR = "../01_data"
PATIENTS_FILE = os.path.join(DATA_DIR, "patients_cleaned.csv")
CONDITIONS_FILE = os.path.join(DATA_DIR, "conditions_cleaned.csv")
ENCOUNTERS_FILE = os.path.join(DATA_DIR, "encounters_cleaned.csv")

def explore_dataset(filepath, name):
    """Explore a single dataset and print summary statistics"""
    print(f"\n{'='*60}")
    print(f"📊 {name.upper()}")
    print(f"{'='*60}")
    
    # Load data
    df = pd.read_csv(filepath)
    
    # Basic info
    print(f"\n📈 Basic Information:")
    print(f"   Total Records: {len(df):,}")
    print(f"   Total Columns: {len(df.columns)}")
    
    # Column names and types
    print(f"\n📋 Columns:")
    for col in df.columns:
        dtype = df[col].dtype
        null_count = df[col].isnull().sum()
        null_pct = (null_count / len(df)) * 100
        print(f"   - {col:30} | {str(dtype):10} | Nulls: {null_count:6} ({null_pct:5.1f}%)")
    
    # Sample data
    print(f"\n🔍 Sample Data (first 3 rows):")
    print(df.head(3).to_string())
    
    return df

def main():
    """Main exploration function"""
    print("\n" + "="*60)
    print("🏥 HEALTHCARE DATA EXPLORATION")
    print("="*60)
    
    # Explore each dataset
    patients_df = explore_dataset(PATIENTS_FILE, "Patients")
    conditions_df = explore_dataset(CONDITIONS_FILE, "Conditions")
    encounters_df = explore_dataset(ENCOUNTERS_FILE, "Encounters")
    
    # Cross-dataset analysis
    print(f"\n{'='*60}")
    print("🔗 CROSS-DATASET ANALYSIS")
    print(f"{'='*60}")
    
    # Check for patient IDs in encounters
    if 'patient' in encounters_df.columns and 'id' in patients_df.columns:
        unique_patients_in_encounters = encounters_df['patient'].nunique()
        total_patients = len(patients_df)
        print(f"\n📊 Patient Coverage:")
        print(f"   Total Patients: {total_patients:,}")
        print(f"   Patients with Encounters: {unique_patients_in_encounters:,}")
        print(f"   Coverage: {(unique_patients_in_encounters/total_patients)*100:.1f}%")
    
    # Encounters per patient
    if 'patient' in encounters_df.columns:
        encounters_per_patient = encounters_df.groupby('patient').size()
        print(f"\n📈 Encounters per Patient:")
        print(f"   Average: {encounters_per_patient.mean():.1f}")
        print(f"   Median: {encounters_per_patient.median():.0f}")
        print(f"   Max: {encounters_per_patient.max():.0f}")
    
    # Date range
    for df, name in [(encounters_df, 'Encounters'), (conditions_df, 'Conditions')]:
        if 'start' in df.columns:
            df['start'] = pd.to_datetime(df['start'], errors='coerce')
            print(f"\n📅 {name} Date Range:")
            print(f"   Earliest: {df['start'].min()}")
            print(f"   Latest: {df['start'].max()}")
    
    print(f"\n{'='*60}")
    print("✅ Exploration Complete!")
    print(f"{'='*60}\n")

if __name__ == "__main__":
    main()

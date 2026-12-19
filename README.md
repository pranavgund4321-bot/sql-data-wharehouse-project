# SQL Data Warehouse Project

This repository implements an enterprise-grade **Data Warehouse Architecture** following the **Bronze, Silver, and Gold** layered architecture pattern for landslide data analysis and reporting.

---

## Architecture Overview

```
 ┌──────────────────────┐     ┌──────────────────────┐     ┌──────────────────────┐
 │     BRONZE LAYER     │ ──> │     SILVER LAYER     │ ──> │      GOLD LAYER      │
 │ (Raw Data Ingestion) │     │ (Cleaned & Standard) │     │ (Aggregates & Views) │
 └──────────────────────┘     └──────────────────────┘     └──────────────────────┘
```

1. **Bronze Layer (`bronze` schema)**: 
   - Raw data ingested directly from source CSV files using automated stored procedures (`bronze.load_bronze`).
   - Tables include raw data loads for inventory, timestamps, and classifications.

2. **Silver Layer (`silver` schema)**: 
   - Cleansed, normalized, and deduplicated tables (`silver.landslide_inventory`).
   - Standardized data types, missing value imputation, and formatting.

3. **Gold Layer (`gold` schema)**: 
   - Business-ready analytical views and aggregated tables (`gold.vw_landslide_summary`) designed for reporting dashboards and machine learning features.

---

## Project Structure

```text
├── datasets/                        # Raw CSV datasets
│   ├── final_data.csv
│   ├── landslide_positive_negative_combined.csv
│   ├── Landslide_UTC_Chunk_4.csv
│   └── NER_Landslide_Inventory_Filtered.csv
├── scripts/
│   └── data_warehouse_pipeline.sql  # Complete ETL & architecture script
├── doc/                             # Documentation and schema diagrams
├── test/                            # Unit tests and validation scripts
└── LICENSE                          # Project license
```
## Project Architecture

<img width="604" height="485" alt="Screenshot 2026-10-02 201809" src="https://github.com/user-attachments/assets/76e2653c-7553-47b0-a8ae-7edc5c021a24" />


---

## Getting Started

1. Run `scripts/data_warehouse_pipeline.sql` in SQL Server Management Studio (SSMS) or your T-SQL compatible environment.
2. Execute the Bronze loader:
   ```sql
   EXEC bronze.load_bronze;
   ```
3. Execute the Silver transformer:
   ```sql
   EXEC silver.load_silver;
   ```
4. Query the Gold analytical views:
   ```sql
   SELECT * FROM gold.vw_landslide_summary;
   ```


# 🚀 Metadata-Driven ETL Framework in Microsoft Fabric

A scalable **metadata-driven ETL framework** built using **Microsoft Fabric Data Pipelines, Fabric Lakehouse, and Fabric SQL Database**. The solution automates file ingestion, audit tracking, dynamic data loading, and generic Slowly Changing Dimension (SCD Type 2) processing using configuration-driven logic rather than hardcoded pipelines. 【1-cc95a4】

---

## 📖 Overview

This project demonstrates how to build an enterprise-style data integration framework where onboarding a new dataset requires only a metadata entry rather than pipeline modifications.

The framework uses:

- Microsoft Fabric Data Pipelines
- Fabric Lakehouse
- Fabric SQL Database
- Metadata-driven orchestration
- Dynamic SQL generation
- Audit & Control tables
- Generic SCD Type 2 processing
- Parent-child pipeline architecture

The entire loading process is controlled through metadata stored in SQL tables, making the framework highly reusable and scalable. 【1-cc95a4】

---

## 🏗️ Solution Architecture

```text
Lakehouse Files
       │
       ▼
PL_RegisterMetadata
       │
       ▼
PL_MetaDataChild
       │
       ▼
audit.FileControl
       │
       ▼
PL_LoadData_Master
       │
       ▼
PL_LoadDataChild
       │
       ▼
Staging Tables (stg)
       │
       ▼
dw.usp_SCD2_Generic
       │
       ▼
Data Warehouse (dw)
```

---

## 🔧 Technologies Used

- Microsoft Fabric
- Fabric Data Pipelines
- Fabric Lakehouse
- Fabric SQL Database
- T-SQL
- Dynamic SQL
- Data Warehousing
- Slowly Changing Dimensions (SCD Type 2)
- SHA2-256 Hashing
- Metadata-Driven ETL Design

---

# 📂 Project Components

## 1. Metadata Registration Framework

### PL_RegisterMetadata

Parent orchestration pipeline responsible for discovering active folder configurations and triggering child pipelines. It reads active records from `audit.ETL_Config` and executes metadata registration for every configured source folder. 【1-cc95a4】

### PL_MetaDataChild

Child pipeline responsible for:

- Retrieving files from Lakehouse folders
- Capturing file names
- Capturing file last-modified timestamps
- Registering files into audit tables
- Detecting updated files

The pipeline calls:

```sql
audit.usp_RegisterFileMetadata
```

which inserts or updates records in:

```sql
audit.FileControl
```

【1-cc95a4】

---

## 2. Data Loading Framework

### PL_LoadData_Master

Master orchestration pipeline responsible for:

- Reading active metadata configurations
- Retrieving source folders
- Retrieving staging tables
- Retrieving target tables
- Truncating target environments
- Invoking child load pipelines

Processing behavior is fully metadata driven. 【1-cc95a4】

### PL_LoadDataChild

Responsible for:

- Loading file information from audit tables
- Reading CSV files from Lakehouse
- Dynamically loading staging tables
- Executing warehouse transformation procedures

Pipeline flow:

```text
Lakehouse Files
      ↓
Copy Activity
      ↓
Staging Tables
      ↓
Generic SCD Type 2 Procedure
      ↓
Data Warehouse
```

【1-cc95a4】

---

# 📊 Metadata Layer

## audit.ETL_Config

Central configuration table that drives the entire framework. 【1-cc95a4】

### Columns

| Column | Purpose |
|----------|----------|
| FolderPath | Source Folder |
| StagingTable | Staging Table |
| TargetTable | Warehouse Table |
| BusinessKeyColumn | Natural Key |
| BusinessColumns | Business Attributes |
| SCDColumns | Change Detection Columns |
| DateColumns | Date Conversion Columns |
| IsActive | Enable / Disable Processing |

### Benefits

✅ No hardcoded table logic

✅ Easy onboarding of new entities

✅ Centralized processing rules

✅ Reusable framework design

---

# 📝 Audit Framework

## audit.FileControl

Tracks all files processed by the framework. 【1-cc95a4】

### Stored Information

- File Name
- Table Name
- Last Modified Date
- Inserted Date
- Updated Date
- Processing Status
- Processed Date

### Status Values

```text
REGISTERED
UPDATED
PROCESSED
```

---

## audit.FileWatermarkControl

Stores watermark information for future incremental load implementations. 【1-cc95a4】

---

# 🗄️ Database Design

## Schemas

```sql
audit
stg
dw
```

【1-cc95a4】

---

## Staging Tables

```text
stg.DimProduct
stg.DimCustomer
stg.DimStore
stg.FactSales
```

These tables hold raw source data loaded from the Lakehouse. 【1-cc95a4】

---

## Warehouse Tables

```text
dw.DimProduct
dw.DimCustomer
dw.DimStore
dw.FactSales
```

Dimension tables maintain complete historical tracking using SCD Type 2 methodology. 【1-cc95a4】

---

# 🔄 Generic SCD Type 2 Framework

The solution contains a reusable SCD Type 2 engine implemented in:

```sql
dw.usp_SCD2_Generic
```

Instead of building table-specific procedures, this framework dynamically generates processing logic using metadata from `audit.ETL_Config`. 【1-cc95a4】

## Features

- Dynamic SQL Generation
- Dynamic Column Selection
- Dynamic Business Key Resolution
- Dynamic Date Conversions
- SHA2-256 Hash Generation
- Generic Change Detection
- Historical Tracking
- Multi-Table Reusability

---

## SCD Type 2 Logic

### Step 1

Read configuration from:

```sql
audit.ETL_Config
```

### Step 2

Generate dynamic expressions for:

- Business Keys
- Business Columns
- Date Columns
- SCD Columns

### Step 3

Generate a SHA2-256 hash for tracked attributes.

```sql
HASHBYTES('SHA2_256', ...)
```

### Step 4

Compare current and previous versions.

### Step 5

Expire old records.

```sql
EndDate = SnapshotDate - 1
IsCurrent = 0
```

### Step 6

Insert new records.

```sql
StartDate
EndDate
IsCurrent
HashValue
```

This enables generic SCD Type 2 processing across multiple dimension tables. 【1-cc95a4】

---

# ⚙️ Stored Procedures

## audit.usp_RegisterFileMetadata

Registers new files and updates modified files using MERGE logic. 【1-cc95a4】

### Responsibilities

- Insert new files
- Detect changed files
- Reset processing status
- Update modification timestamps

---

## stg.usp_TruncateTable

Dynamically truncates staging and target tables before a load. 【1-cc95a4】

---

## dw.usp_SCD2_Generic

Metadata-driven SCD Type 2 engine. 【1-cc95a4】

---

## dw.usp_updateFileStatus

Updates file processing indicators inside audit tables. 【1-cc95a4】

---

# 🛒 Sample Business Domains

The framework was tested using retail-style datasets.

## Dimensions

- Products
- Customers
- Stores
- Promotions

## Fact Table

- Sales

The Sales fact table includes foreign-key relationships to all dimensions, supporting reporting and analytics scenarios. 【1-cc95a4】

---

# ▶️ Execution Flow

```text
1. Upload files to Lakehouse folders

2. Run PL_RegisterMetadata

3. Execute PL_MetaDataChild

4. Register files in audit.FileControl

5. Run PL_LoadData_Master

6. Truncate staging and target tables

7. Execute PL_LoadDataChild

8. Load files into staging tables

9. Run dw.usp_SCD2_Generic

10. Populate warehouse tables

11. Update processing status
```

---

# 📈 Results

The framework successfully demonstrates:

- Automated metadata registration
- Dynamic file discovery
- Lakehouse-to-SQL loading
- Metadata-driven orchestration
- Generic SCD Type 2 processing
- Audit tracking
- Historical data preservation

These capabilities mimic common enterprise data platform patterns used in modern data warehousing solutions. 【1-cc95a4】

---

# 📁 Repository Structure

```text
fabric-metadata-driven-etl/
│
├── README.md
│
├── pipelines/
│   ├── PL_RegisterMetadata.json
│   ├── PL_MetaDataChild.json
│   ├── PL_LoadData_Master.json
│   └── PL_LoadDataChild.json
│
├── sql/
│   ├── CreateSchemas.sql
│   ├── CreateTables.sql
│   ├── CreateProcedures.sql
│   └── SampleMetadata.sql
│
├── screenshots/
│
└── sample-data/
```

---

# 🎯 Key Data Engineering Concepts Demonstrated

- Microsoft Fabric Development
- Data Pipeline Orchestration
- Metadata-Driven ETL
- Dynamic SQL
- Parent-Child Pipeline Design
- Data Warehouse Modeling
- Slowly Changing Dimensions (Type 2)
- Audit & Control Tables
- Generic Framework Design
- Lakehouse Architecture
- Data Governance

---

# 🚀 Future Enhancements

- Incremental Fact Loading
- Watermark-Based Processing
- Error Logging Framework
- Data Quality Validation
- Monitoring Dashboard
- CI/CD Deployment using Fabric Git Integration

---

# 👨‍💻 Author

**Abdallah El Rifai**

Data Engineer

Skills:
- Microsoft Fabric
- Azure Data Engineering
- SQL
- PySpark
- Data Warehousing
- ETL Development

---

# ⭐ Key Takeaway

This project showcases how metadata-driven architecture can eliminate hardcoded ETL logic and enable scalable onboarding of new datasets through configuration alone. By combining Microsoft Fabric pipelines, Lakehouse storage, SQL Database, audit controls, and a reusable SCD Type 2 engine, the solution demonstrates enterprise-level data engineering design patterns and best practices.

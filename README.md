# MzansiPay Analytics — End-to-End Medallion Data Warehouse (`Microsoft Fabric` + `dbt`)

An analytics engineering portfolio project modeling South African fintech payment transactions (ZAR) across a **Bronze → Silver → Gold Medallion Architecture** in **Microsoft Fabric** using **dbt Core (`dbt-fabric`)**.

---

## Architecture Overview

```text
[ Python Synthetic Generator ]
              │
              ▼
┌───────────────────────────────┐
│  BRONZE (Fabric Lakehouse)    │  lh_mzansipay_bronze.dbo
│  • raw_customers (500)        │  Raw Delta tables with unstandardized SA province
│  • raw_merchants (12)         │  codes, NULLs, and 50 intentional duplicate TXs
│  • raw_transactions (15,050)  │
└──────────────┬────────────────┘
               │  {{ source('mzansipay_bronze', '...') }}
               ▼
┌───────────────────────────────┐
│  SILVER (dbt Staging Views)   │  wh_mzansipay_dbt.dbt_dev_silver
│  • stg_customers              │  Province standardization (GP → Gauteng, KZN → KwaZulu-Natal),
│  • stg_merchants              │  whitespace trimming, and ROW_NUMBER() deduplication
│  • stg_transactions           │  yielding 15,000 clean transactions
└──────────────┬────────────────┘
               │  {{ ref('stg_...') }}
               ▼
┌───────────────────────────────┐
│  GOLD (dbt Star Schema)       │  wh_mzansipay_dbt.dbt_dev_gold
│  • dim_customers              │  Surrogate keys (customer_sk, merchant_sk, date_sk),
│  • dim_merchants              │  2025–2027 continuous calendar spine, and central
│  • dim_dates                  │  fact table with 24 automated dbt data-quality tests
│  • fct_transactions           │
└──────────────┬────────────────┘
               │
               ▼
       [ Power BI / BI ]

### Tech Stack

• Cloud Data Platform: Microsoft Fabric (OneLake Lakehouse + Data Warehouse)
• Transformation & Modeling: dbt Core (1.12.8) & dbt-fabric (1.12.0)
• Languages: T-SQL, Jinja, YAML, Python
• Data Quality & Lineage: 24 automated dbt schema tests (unique, not_null, accepted_values, relationships) + dbt docs DAG lineage
• Version Control: Git & GitHub


mzansipay-analytics/
├── mzansipay_dbt/
│   ├── dbt_project.yml             # Folder materializations (views vs. tables) & custom schemas
│   ├── macros/                     # Reusable Jinja SQL helpers
│   └── models/
│       ├── staging/
│       │   ├── sources.yml         # Cross-database OneLake Bronze source definitions
│       │   ├── schema.yml          # Staging column documentation & data-quality tests
│       │   ├── stg_customers.sql
│       │   ├── stg_merchants.sql
│       │   └── stg_transactions.sql
│       └── marts/
│           ├── schema.yml          # Star schema primary & foreign-key integrity tests
│           ├── dim_customers.sql
│           ├── dim_merchants.sql
│           ├── dim_dates.sql
│           └── fct_transactions.sql
└── README.md



Data Quality & Testing

Every dbt build executes 24 automated data-quality checks across Silver and Gold:
• Deduplication Verification: Confirms stg_transactions and fct_transactions contain 15,000 unique transaction_id rows (unique + not_null).
• Domain Validation: Validates status values (Completed, Reversed, Failed - insufficient funds) and standardized South African provinces.
• Star Schema Referential Integrity: Enforces relationships tests between fct_transactions foreign keys (customer_sk, merchant_sk, date_sk) and every dimension table.


Local Setup Guide (Windows + dbt-fabric)


1. Prerequisites

1. Python 3.11 or 3.12 (64-bit)
2. Microsoft ODBC Driver 18 for SQL Server
    powershell
    winget install Microsoft.msodbcsql.18
3. Azure CLI (az)
    powershell
    winget install Microsoft.AzureCLI

    (In Git Bash, ensure the Azure CLI directory is on your PATH):
    export PATH="\$PATH:/c/Program Files/Microsoft SDKs/Azure/CLI2/wbin"
echo 'export PATH="\$PATH:/c/Program Files/Microsoft SDKs/Azure/CLI2/wbin"' >> ~/.bashrc


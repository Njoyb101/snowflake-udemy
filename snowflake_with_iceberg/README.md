# Azure Iceberg
```
[ Azure Entra ID & ADLS ] ◄──(1. Grant "Blob Reader")─── [ CREATE STORAGE INTEGRATION ]
         │                                                             │
         │                                                             ▼
         │                                                [ CREATE STAGE @ext_stage ]
         │                                                             │
         │ (2. Reads raw CSV via Storage Integration)                  │
         ▼                                                             ▼
[ Azure: /raw-csv/sales.csv ] ────────────────────────────► ┌──────────────────────┐
                                                            │  Snowflake Warehouse │
[ Azure Entra ID & ADLS ] ◄──(3. Grant "Blob Contributor")─ │    (iceberg_wh)      │
         │                                                  │                      │
         ▼                                                  │ • Parses CSV rows    │
[ CREATE EXTERNAL VOLUME ] ──► [ CREATE ICEBERG TABLE ] ──► │ • Converts to Parquet│
                                          │                 │ • Builds Iceberg JSON│
                                          │                 └──────────┬───────────┘
                                          │                            │
                         (4a. Updates     │           (4b. Writes via  │
                          Catalog Pointer)│            External Volume)│
                                          ▼                            ▼
                        [ Snowflake Catalog: Sales ]   [ Azure: /iceberg-tables/sales/ ]
                          • Schema & Permissions         ├── /data/     (*.parquet)
                          • Latest Snapshot Pointer      └── /metadata/ (*.json & *.avro)
                                          │
                                          ▼
                            [ SELECT * FROM Sales ]

```

```mermaid
flowchart LR
    %% Azure & Security Setup
    Azure_IAM[("Azure Entra ID & ADLS IAM")]
    Storage_Int["CREATE STORAGE INTEGRATION<br/>(azure_csv_int)"]
    Ext_Vol["CREATE EXTERNAL VOLUME<br/>(azure_ext_vol)"]

    %% Snowflake Logical Objects
    Stage["CREATE STAGE<br/>(@ext_stage)"]
    Iceberg_DDL["CREATE ICEBERG TABLE<br/>(iceberg_schema.Sales)"]

    %% Storage & Compute
    Raw_CSV[("Azure ADLS:<br/>/raw-csv/sales.csv")]
    Warehouse[["Snowflake Warehouse (iceberg_wh)<br/>1. Parses CSV rows<br/>2. Converts to Parquet<br/>3. Builds Iceberg JSON & Avro"]]

    %% Final Destinations
    Catalog[("Snowflake Catalog: Sales<br/>• Schema & Permissions<br/>• Latest Snapshot Pointer")]
    Iceberg_Files[("Azure ADLS: /iceberg-tables/sales/<br/>├── /data/ (*.parquet)<br/>└── /metadata/ (*.json & .avro)")]
    Query(["SELECT * FROM iceberg_schema.Sales"])

    %% Connections
    Storage_Int -- "1. Grant 'Blob Data Reader'" --> Azure_IAM
    Storage_Int --> Stage
    Azure_IAM -. "Authenticates read" .-> Raw_CSV
    Stage --> Warehouse
    Raw_CSV -- "2. COPY INTO reads CSV" --> Warehouse

    Ext_Vol -- "3. Grant 'Blob Data Contributor'" --> Azure_IAM
    Ext_Vol --> Iceberg_DDL
    Iceberg_DDL -- "Registers table" --> Catalog
    Iceberg_DDL --> Warehouse

    Warehouse -- "4a. Updates snapshot pointer" --> Catalog
    Warehouse -- "4b. Writes files via External Volume" --> Iceberg_Files
    Catalog --> Query

```

#  AWS Iceberg
```mermaid
sequenceDiagram
    autonumber
    actor User as Data Engineer
    participant AWS as AWS (S3 & IAM)
    participant SF as Snowflake (ACCOUNTADMIN / myrole)

    Note over User, AWS: Phase 1: AWS S3 & Initial IAM Setup
    User->>AWS: Create S3 bucket (snowicebergudemy)
    User->>AWS: Create IAM Policy (Read, Write, List, Delete on S3)
    User->>AWS: Create IAM Role with Policy & Dummy External ID ("0000")
    AWS-->>User: Return IAM Role ARN

    Note over User, SF: Phase 2: Snowflake External Volume Setup
    User->>SF: CREATE EXTERNAL VOLUME (pointing to S3 path & IAM Role ARN)
    User->>SF: DESC EXTERNAL VOLUME
    SF-->>User: Return STORAGE_AWS_IAM_USER_ARN & STORAGE_AWS_EXTERNAL_ID

    Note over User, AWS: Phase 3: Close the Cross-Account Trust Loop
    User->>AWS: Update IAM Role Trust Policy with Snowflake ARN & External ID
    AWS-->>User: Trust relationship active

    Note over User, SF: Phase 4: Create & Populate Iceberg Table
    User->>SF: GRANT USAGE ON EXTERNAL VOLUME to myrole
    User->>SF: CREATE ICEBERG TABLE (CATALOG = 'SNOWFLAKE')
    User->>SF: INSERT INTO my_iceberg_table
    SF->>AWS: Assume IAM Role (sts:AssumeRole)
    AWS-->>SF: Temporary security credentials granted
    SF->>AWS: Write Parquet data files & Iceberg metadata JSON to S3
    AWS-->>SF: Write confirmed
    SF-->>User: Iceberg table ready for querying

```
---
```mermaid
flowchart TD
    subgraph AWS_Setup ["1. AWS S3 & Initial IAM Setup"]
        A1["Create S3 Bucket<br/>(snowicebergudemy)"] --> A2["Create IAM Policy<br/>(Read, Write, List, Delete)"]
        A2 --> A3["Create IAM Role<br/>Attach Policy + Dummy External ID ('0000')"]
        A3 --> A4(["Copy IAM Role ARN"])
    end

    subgraph SF_Volume ["2. Snowflake External Volume"]
        S1["Switch to ACCOUNTADMIN"] --> S2["CREATE EXTERNAL VOLUME<br/>Link S3 Path & IAM Role ARN"]
        S2 --> S3["Run DESC EXTERNAL VOLUME"]
        S3 --> S4(["Copy Snowflake IAM User ARN<br/>& External ID"])
    end

    subgraph AWS_Trust ["3. Close Trust Loop in AWS"]
        T1["Edit IAM Role Trust Relationship"] --> T2["Replace Dummy ID with<br/>Snowflake ARN & External ID"]
    end

    subgraph SF_Iceberg ["4. Create & Load Iceberg Table"]
        I1["GRANT USAGE ON EXTERNAL VOLUME<br/>to working role (myrole)"] --> I2["CREATE ICEBERG TABLE<br/>(CATALOG = 'SNOWFLAKE')"]
        I2 --> I3["INSERT / Load Data"]
    end

    subgraph S3_Storage ["5. S3 Storage Output"]
        O1[("S3 Bucket: snowicebergudemy<br/>• Parquet Data Files<br/>• Iceberg Metadata JSON")]
    end

    A4 --> S2
    S4 --> T1
    T2 -.->|"Authorizes Cross-Account Access"| I1
    I3 ==>|"Writes Data & Metadata"| O1

```
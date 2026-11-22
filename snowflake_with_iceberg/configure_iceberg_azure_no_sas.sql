-- ============================================================================
-- PREREQUISITES & ARCHITECTURE OVERVIEW
-- ============================================================================
-- Storage Account: icebergstorageaccount1
-- Container:       iceberg-container
--   ├── /raw-csv/               --> Source CSV files (Read via Storage Integration)
--   └── /iceberg-tables/sales/  --> Iceberg Parquet & metadata (Managed via External Volume)
--
-- NOTE ON TENANT ID: AZURE_TENANT_ID is required once so Snowflake knows which 
-- Entra ID directory to link with, but it is a routing ID—not a secret credential.
-- Setting it as a variable at the top keeps it out of the main DDL blocks.
-- ============================================================================

SET my_tenant_id = '<your-entra-tenant-id>'; -- Get from Azure Portal -> Microsoft Entra ID

-- 1. Setup Snowflake Compute & Namespace
CREATE WAREHOUSE IF NOT EXISTS iceberg_wh;
CREATE DATABASE IF NOT EXISTS iceberg_db;
CREATE SCHEMA IF NOT EXISTS iceberg_db.iceberg_schema;

USE WAREHOUSE iceberg_wh;
USE DATABASE iceberg_db;
USE SCHEMA iceberg_schema;

-- ============================================================================
-- 2. EXTERNAL VOLUME (For Snowflake to read/write Iceberg Parquet & Metadata)
-- ============================================================================
CREATE OR REPLACE EXTERNAL VOLUME azure_ext_vol 
  STORAGE_LOCATIONS = (
    (
      NAME = 'AZURE_UKSOUTH' 
      STORAGE_PROVIDER = 'AZURE' 
      STORAGE_BASE_URL = 'azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/' 
      AZURE_TENANT_ID = $my_tenant_id
    )
  );

-- Run this to inspect the generated Azure App details:
DESC EXTERNAL VOLUME azure_ext_vol;

-- MANUAL AZURE STEPS FOR EXTERNAL VOLUME:
-- 1. Copy the "AZURE_CONSENT_URL" value from the output above, open it in a browser, and click Accept.
-- 2. Copy the "AZURE_MULTI_TENANT_APP_NAME" value (e.g., pf545ysnowflakepacint_...).
-- 3. In Azure Portal -> Storage Account (icebergstorageaccount1) -> Access Control (IAM):
--    Assign the "Storage Blob Data Contributor" role to that AZURE_MULTI_TENANT_APP_NAME.
--    (Contributor is required so Snowflake can write Iceberg Parquet & metadata files).

-- ============================================================================
-- 3. STORAGE INTEGRATION (Replaces AZURE_SAS_TOKEN for reading raw CSVs)
-- ============================================================================
CREATE OR REPLACE STORAGE INTEGRATION azure_csv_int
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'AZURE'
  ENABLED = TRUE
  AZURE_TENANT_ID = $my_tenant_id
  STORAGE_ALLOWED_LOCATIONS = ('azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/raw-csv/');

-- Run this to inspect the generated Azure App details for the integration:
DESC STORAGE INTEGRATION azure_csv_int;

-- MANUAL AZURE STEPS FOR STORAGE INTEGRATION:
-- 1. Copy the "AZURE_CONSENT_URL" from this output, open it in a browser, and click Accept.
-- 2. Copy the "AZURE_MULTI_TENANT_APP_NAME" from this output.
-- 3. In Azure Portal -> Storage Account (icebergstorageaccount1) -> Access Control (IAM):
--    Assign the "Storage Blob Data Reader" role to this AZURE_MULTI_TENANT_APP_NAME.
--    (Reader is sufficient since Snowflake only reads raw CSVs from this path).

-- ============================================================================
-- 4. CREATE ICEBERG TABLE & EXTERNAL STAGE
-- ============================================================================

-- Create the Iceberg Table
-- NOTE: BASE_LOCATION is relative to the External Volume's STORAGE_BASE_URL, 
-- so do NOT repeat the container name here.
-- Icberg Table Loc URI : azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/iceberg-tables/sales/
-- Icberg Table Loc  : icebergstorageaccount1/iceberg-container/iceberg-tables/sales/

CREATE OR REPLACE ICEBERG TABLE iceberg_schema.Sales (
    Year INT,
    State STRING,
    Region STRING,
    Product STRING,
    Sales INT
)
CATALOG = 'SNOWFLAKE'
EXTERNAL_VOLUME = 'azure_ext_vol'
BASE_LOCATION = 'iceberg-tables/sales/';

-- Create the External Stage using the Storage Integration (No SAS Token needed!)
CREATE OR REPLACE STAGE iceberg_schema.ext_stage
  URL = 'azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/raw-csv/'
  STORAGE_INTEGRATION = azure_csv_int;

-- ============================================================================
-- 5. LOAD DATA & VERIFY
-- ============================================================================

-- Verify Snowflake can see your CSV files in the stage without a SAS token
LIST @iceberg_schema.ext_stage;

-- Load CSV data from the Stage into the Iceberg Table
-- (Snowflake reads the CSVs via Storage Integration and writes Parquet/Iceberg metadata via External Volume)
COPY INTO iceberg_schema.Sales
FROM @iceberg_schema.ext_stage
FILE_FORMAT = (
   TYPE = 'CSV'
   FIELD_OPTIONALLY_ENCLOSED_BY = '"'
   SKIP_HEADER = 1
);

-- Query the Iceberg table
SELECT * FROM iceberg_schema.Sales;

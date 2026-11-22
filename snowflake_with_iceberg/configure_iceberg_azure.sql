-- same account of ADLS Gen2 &  Snowflake
-- New Storage Account: icebergstorageaccount1
-- New Storage Account Container for source data : iceberg-container
-- New Storage Account Container Directory for source data : iceberg-dir

-- Whole thing is : icebergstorageaccount1/iceberg-container/iceberg-dir

CREATE WAREHOUSE iceberg_wh;

CREATE DATABASE iceber_db;

CREATE SCHEMA iceberg_schema;

USE DATABASE iceber_db;

USE SCHEMA iceberg_schema;

CREATE EXTERNAL VOLUME azure_ext_vol STORAGE_LOCATIONS = (
   (
      NAME = 'AZURE_UKSOUTH' 
      STORAGE_PROVIDER = 'AZURE' 
      STORAGE_BASE_URL = 'azure://<storage-account>.blob.core.windows.net/<container-name>/' 
      AZURE_TENANT_ID = '' -- get from entra id
   )
);

DESC EXTERNAL VOLUME azure_ext_vol;
--get the  STORAGE_LOCATION property value 

-- {
--     "NAME": "AZURE_UKSOUTH",
--     "STORAGE_PROVIDER": "AZURE",
--     "STORAGE_BASE_URL": "azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/",
--     "STORAGE_ALLOWED_LOCATIONS": [
--         "azure://icebergstorageaccount1.blob.core.windows.net/iceberg-container/*"
--     ],
--     "AZURE_TENANT_ID": "f1be0d3d-d78a-4fb5-a68f-4a66a710c21c",
--     "AZURE_MULTI_TENANT_APP_NAME": "pf545ysnowflakepacint_1734715950743",
--     "AZURE_CONSENT_URL": "https://login.microsoftonline.com/f1be0d3d-d78a-4fb5-a68f-4a66a710c21c/oauth2/authorize?client_id=c722fe37-6467-44c2-b2b5-ce258603e831&response_type=code",
--     "ENCRYPTION_TYPE": "NONE",
--     "ENCRYPTION_KMS_KEY_ID": ""
-- }

-- copy this "AZURE_CONSENT_URL" in a new web page and give consent
-- Storage Account IAM add Azure Blob Data Contributor access to this AZURE_MULTI_TENANT_APP_NAME



CREATE OR REPLACE ICEBERG TABLE iceberg_schema.Sales (
    Year INT,
    State STRING,
    Region STRING,
    Product STRING,
    Sales INT
)
CATALOG = 'SNOWFLAKE'
EXTERNAL_VOLUME = 'azure_ext_vol'
BASE_LOCATION = '<container-name>/<directory-name>'; -- iceberg-container/iceberg-dir



CREATE OR REPLACE  STAGE ext_stage
URL = 'azure://<Storage-Acccount>.blob.core.windows.new/<container-name>/<directory-name>'
CREDENTIALS = (AZURE_SAS_TOKEN = '<SAS TOKEN>')


COPY INTO iceberg_schema.Sales
FROM @ext_stage
FILE_FORMAT = (
   TYPE='CSV'
   FIELD_OPTIONALLY_ENCLOSED_BY= '"'
   SKIP_HEADER=1
);


SELECT * FROM iceberg_schema.Sales ;




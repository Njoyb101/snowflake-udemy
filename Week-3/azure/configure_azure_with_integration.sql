USE DATABASE DEMO_DB;
USE DATABASE OUR_FIRST_DB;


-- create integration object that contains the access information
CREATE OR REPLACE STORAGE INTEGRATION azure_integration
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = AZURE
  ENABLED = TRUE
  AZURE_TENANT_ID = ''
  STORAGE_ALLOWED_LOCATIONS = (
   'azure://<storage-account>.blob.core.windows.net/<container-name>',
   'azure://<storage-account>.blob.core.windows.net/<container-name-2>');


DESC STORAGE INTEGRATION azure_integration ;
-- Get the AZURE_CONSENT_URL 
-- copy this "AZURE_CONSENT_URL" in a new web page and give consent
-- Storage Account IAM add Azure Blob Data Contributor access to this AZURE_MULTI_TENANT_APP_NAME


-- create file format
create or replace file format demo_db.public.fileformat_azure
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;



-- create stage object
create or replace stage demo_db.public.stage_azure
    STORAGE_INTEGRATION = azure_integration
    URL = 'azure://<storage-account>.blob.core.windows.net/<container-name>'
    FILE_FORMAT = fileformat_azure;


-- list files
LIST @demo_db.public.stage_azure;


-- Select data
SELECT *  FROM @demo_db.public.stage_azure ;

create or replace table happiness (
    country_name varchar,
    regional_indicator varchar,
    ladder_score number(4,3),
    standard_error number(4,3),
    upperwhisker number(4,3),
    lowerwhisker number(4,3),
    logged_gdp number(5,3),
    social_support number(4,3),
    healthy_life_expectancy number(5,3),
    freedom_to_make_life_choices number(4,3),
    generosity number(4,3),
    perceptions_of_corruption number(4,3),
    ladder_score_in_dystopia number(4,3),
    explained_by_log_gpd_per_capita number(4,3),
    explained_by_social_support number(4,3),
    explained_by_healthy_life_expectancy number(4,3),
    explained_by_freedom_to_make_life_choices number(4,3),
    explained_by_generosity number(4,3),
    explained_by_perceptions_of_corruption number(4,3),
    dystopia_residual number (4,3)
);


COPY INTO HAPPINESS FROM @demo_db.public.stage_azure ;


SELECT *  FROM  HAPPINESS ;
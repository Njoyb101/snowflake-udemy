create database demo_db;

CREATE OR REPLACE demo_db.public.ICEBERG TABLE customer_iceberg (
    c_custkey INTEGER,
    c_name STRING,
    c_address STRING,
    c_nationkey INTEGER,
    c_phone STRING,
    c_acctbal INTEGER,
    c_mktsegment STRING,
    c_comment STRING
)  
    CATALOG='SNOWFLAKE'
    CLUSTER BY (trim(c_mktsegment))
    EXTERNAL_VOLUME='exvol'
    BASE_LOCATION='';

INSERT INTO customer_iceberg
  SELECT * FROM snowflake_sample_data.tpch_sf1.customer limit 20;

select * from customer_iceberg where c_custkey=60001

delete from customer_iceberg where c_custkey=60001
   
update customer_iceberg
set c_address='ABC'
where c_custkey in(60019);

/*******************************************************************************/
-- working with clustering.
CREATE OR REPLACE TABLE customer_iceberg_big_snow_ord (
C_CUSTOMER_SK STRING, 
C_CUSTOMER_ID STRING, 
C_CURRENT_CDEMO_SK STRING, 
C_CURRENT_HDEMO_SK STRING, 
C_CURRENT_ADDR_SK STRING, 
C_FIRST_SHIPTO_DATE_SK STRING, 
C_FIRST_SALES_DATE_SK STRING, 
C_SALUTATION STRING, 
C_FIRST_NAME STRING, 
C_LAST_NAME STRING, 
C_PREFERRED_CUST_FLAG STRING, 
C_BIRTH_DAY STRING, 
C_BIRTH_MONTH STRING, 
C_BIRTH_YEAR STRING, 
C_BIRTH_COUNTRY STRING, 
C_LOGIN STRING, 
C_EMAIL_ADDRESS STRING, 
C_LAST_REVIEW_DATE STRING
)  
CLUSTER BY (C_BIRTH_COUNTRY)  

INSERT INTO customer_iceberg_big_snow
  SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF100TCL.CUSTOMER;

INSERT INTO customer_iceberg_big_snow_ord
  SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF100TCL.CUSTOMER order by c_birth_country

SELECT SYSTEM$CLUSTERING_INFORMATION('customer_iceberg_big_snow', '(c_birth_country)');
SELECT SYSTEM$CLUSTERING_INFORMATION('customer_iceberg_big_snow_ord', '(c_birth_country)');


/******************** Testing iceberg function ******************/

CREATE OR REPLACE ICEBERG TABLE customer_iceberg_big (
C_CUSTOMER_SK STRING, 
C_CUSTOMER_ID STRING, 
C_CURRENT_CDEMO_SK STRING, 
C_CURRENT_HDEMO_SK STRING, 
C_CURRENT_ADDR_SK STRING, 
C_FIRST_SHIPTO_DATE_SK STRING, 
C_FIRST_SALES_DATE_SK STRING, 
C_SALUTATION STRING, 
C_FIRST_NAME STRING, 
C_LAST_NAME STRING, 
C_PREFERRED_CUST_FLAG STRING, 
C_BIRTH_DAY STRING, 
C_BIRTH_MONTH STRING, 
C_BIRTH_YEAR STRING, 
C_BIRTH_COUNTRY STRING, 
C_LOGIN STRING, 
C_EMAIL_ADDRESS STRING, 
C_LAST_REVIEW_DATE STRING
)  
CATALOG='SNOWFLAKE'
CLUSTER BY (C_BIRTH_COUNTRY)
EXTERNAL_VOLUME='exvol'
BASE_LOCATION='';

INSERT INTO customer_iceberg_big
  SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF100TCL.CUSTOMER 
  where c_birth_country='MYANMAR'
  limit 2;

select * from customer_iceberg_big where c_birth_country='MYANMAR'

SELECT SYSTEM$CLUSTERING_INFORMATION('customer_iceberg_big', '(c_birth_country)');


/********************** Time travel **************************/

SELECT * FROM customer_iceberg AT(OFFSET => -60*2);
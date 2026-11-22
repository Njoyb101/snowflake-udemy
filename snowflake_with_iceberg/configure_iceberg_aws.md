# Iceberg with S3
1. same account of S3 &  Snowflake
2. Create S3 Bucket : `snowicebergudemy`
3. Set up IAM Policy 
```json
{
 "Version": "2012-10-17",
 "Statement": [
     {
         "Effect": "Allow",
         "Action": [
           "s3:PutObject",
           "s3:GetObject",
           "s3:GetObjectVersion",
           "s3:DeleteObject",
           "s3:DeleteObjectVersion"
         ],
         "Resource": "arn:aws:s3:::<bucket>/<prefix>/*"
     },
     {
         "Effect": "Allow",
         "Action": [
             "s3:ListBucket",
             "s3:GetBucketLocation"
         ],
         "Resource": "arn:aws:s3:::<bucket>",
         "Condition": {
             "StringLike": {
                 "s3:prefix": [
                     "<prefix>/*"
                 ]
             }
         }
     }
 ]
}

```
4. Create IAM Role :
   - Select  AWS Account/ 3rd Party
   - Requires External ID for Assume Role
   - Fill with Dummy ID : `0000`
   - Add the Policy

5. In Snowflake Switch to  role : `ACCOUNTADMIN`
6. Create External Storage Integration
```sql
CREATE STORAGE INTEGRATION <integration_name>
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = '<iam_role>'
  STORAGE_ALLOWED_LOCATIONS = ('<protocol>://<bucket>/<path>/', '<protocol>://<bucket>/<path>/')
  [ STORAGE_BLOCKED_LOCATIONS = ('<protocol>://<bucket>/<path>/', '<protocol>://<bucket>/<path>/') ]
```
7. Retrieve the AWS IAM user for your Snowflake account
```sql
DESC INTEGRATION <integration_name>;
```
8. Notedown `STORAGE_AWS_IAM_USER_ARN` & `STORAGE_AWS_EXTERNAL_ID`
9. In IAM Trust Relationship :
```json
{
  "Version": "2012-10-17",
  "Statement": [
 {
   "Sid": "",
   "Effect": "Allow",
   "Principal": {
     "AWS": "<STORAGE_AWS_IAM_USER_ARN>"
   },
   "Action": "sts:AssumeRole",
   "Condition": {
     "StringEquals": {
       "sts:ExternalId": "<STORAGE_AWS_EXTERNAL_ID>"
     }
   }
 }
  ]
}
```
10. Create an external stage
```sql
GRANT CREATE STAGE ON SCHEMA public TO ROLE myrole;

GRANT USAGE ON INTEGRATION s3_int TO ROLE myrole;


USE SCHEMA mydb.public;

CREATE STAGE my_s3_stage
  STORAGE_INTEGRATION = s3_int
  URL = 's3://bucket1/path1/'
  FILE_FORMAT = my_csv_format;

```
11. Verify the connection
```sql
LIST @my_s3_stage;
```
12. Load data into a standard Snowflake table
```sql
CREATE OR REPLACE TABLE my_target_table (
    id INT,
    name STRING,
    created_at TIMESTAMP
);

COPY INTO my_target_table
FROM @my_s3_stage
FILE_FORMAT = (FORMAT_NAME = 'my_csv_format')
ON_ERROR = 'ABORT_STATEMENT';

SELECT * FROM my_target_table LIMIT 10;
```
13. Create an External Volume (Required for Apache Iceberg Tables)
```sql
USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE EXTERNAL VOLUME my_iceberg_ext_vol
   STORAGE_LOCATIONS = (
      (
         NAME = 'my-s3-us-east-1'
         STORAGE_PROVIDER = 'S3'
         STORAGE_BASE_URL = 's3://snowicebergudemy/iceberg/'
         STORAGE_AWS_ROLE_ARN = '<iam_role>'
      )
   );
```

14. Retrieve External Volume AWS details & update IAM Trust Policy
```sql
DESC EXTERNAL VOLUME my_iceberg_ext_vol;
```
- Notedown `STORAGE_AWS_IAM_USER_ARN` & the new `STORAGE_AWS_EXTERNAL_ID` from `STORAGE_LOCATION_1`
- Update the AWS IAM Role Trust Relationship (from Step 9) to allow both External IDs:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "",
      "Effect": "Allow",
      "Principal": {
        "AWS": "<STORAGE_AWS_IAM_USER_ARN>"
      },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": {
          "sts:ExternalId": [
            "<INTEGRATION_STORAGE_AWS_EXTERNAL_ID>",
            "<VOLUME_STORAGE_AWS_EXTERNAL_ID>"
          ]
        }
      }
    }
  ]
}
```

15. Grant privileges and create the Iceberg Table
```sql
GRANT USAGE ON EXTERNAL VOLUME my_iceberg_ext_vol TO ROLE myrole;

USE ROLE myrole;
USE SCHEMA mydb.public;

CREATE OR REPLACE ICEBERG TABLE my_iceberg_table (
    id INT,
    name STRING,
    created_at TIMESTAMP
)
    CATALOG = 'SNOWFLAKE'
    EXTERNAL_VOLUME = 'my_iceberg_ext_vol'
    BASE_LOCATION = 'my_table_data/';

INSERT INTO my_iceberg_table 
SELECT * FROM my_target_table;
```



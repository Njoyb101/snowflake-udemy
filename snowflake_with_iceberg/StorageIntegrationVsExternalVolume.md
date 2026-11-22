# Snowflake: Storage Integration vs. External Volume

The main difference comes down to **what Snowflake objects use them**: a **Storage Integration** connects Snowflake to cloud storage for **stages and traditional data loading**, while an **External Volume** is built specifically for **Apache Iceberg tables**.

Both are account-level objects that store an IAM entity so you don't have to pass explicit cloud credentials (like access keys), but they serve different architectures.

## Side-by-Side Comparison

| Feature | Storage Integration | External Volume |
| :--- | :--- | :--- |
| **Primary Use Case** | Bulk data loading/unloading (`COPY INTO`), Snowpipe, and External Tables. | Storing data files (Parquet), metadata, and manifests for Apache Iceberg tables. |
| **Attached Object** | External Stages (`CREATE STAGE ... STORAGE_INTEGRATION = ...`). | Iceberg Tables (`CREATE ICEBERG TABLE ... EXTERNAL_VOLUME = ...`). |
| **Supported Formats** | Any file format (CSV, JSON, Parquet, Avro, ORC, XML). | Apache Iceberg format (Parquet data files + Iceberg JSON/Avro metadata). |
| **Access Pattern** | Reads/writes raw files for ingestion or export. | Manages full ACID transactions, time travel, and schema evolution directly in your cloud bucket. |
| **Path Configuration** | Defines `STORAGE_ALLOWED_LOCATIONS` and `STORAGE_BLOCKED_LOCATIONS`. | Defines explicit `STORAGE_LOCATIONS` (with active/inactive status for multi-region/failover setups). |

## When to Use Which

* **Use a Storage Integration** when you are building standard ETL/ELT pipelines. You create the integration, attach it to an External Stage, and run `COPY INTO` commands to move files between AWS S3/Azure/GCS and native Snowflake tables.
* **Use an External Volume** when you are adopting an open lakehouse architecture. You create an External Volume so Snowflake can read and write Iceberg tables directly in your own cloud storage, allowing external engines (like Spark or Trino) to query the exact same data without duplicating it.

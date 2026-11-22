CREATE TABLE fruits (
    id bigint,
    fruit string,
    berry boolean,
    update_timestamp timestamp
)
PARTITIONED BY (berry)
LOCATION 's3://snowicebergudemy/tables/fruits/' -- adjust to your S3 bucket name
TBLPROPERTIES ('table_type'='ICEBERG');

INSERT INTO fruits (id, fruit, berry) 
    VALUES (1,'Apple', false), 
           (2, 'Banana', false), 
           (3, 'Orange', false), 
           (4, 'Blueberry', true), 
           (5, 'Raspberry', true), 
           (6, 'Pear', false);


SELECT * 
FROM fruits 
ORDER BY berry;

UPDATE fruits 
SET fruit = 'Bilberry' 
WHERE fruit = 'Blueberry';


DELETE FROM fruits 
WHERE fruit = 'Banana';


SELECT * 
FROM fruits 
ORDER BY berry;


SELECT * FROM "fruits$files";
SELECT * FROM "fruits$manifests";
SELECT * FROM "fruits$history";
SELECT * FROM "fruits$partitions";
SELECT * FROM "fruits$snapshots";
SELECT * FROM "fruits$refs";


SELECT * 
FROM "fruits$history";


SELECT snapshot_id, summary 
FROM "fruits$snapshots";

/***************************************************************************/

CREATE TABLE logs (
  level string,
  event_ts timestamptz,
  message string
) PARTITIONED BY (
  level,
  days(event_ts)
)

/** Transform options **/

year, month, day, and hour - Partitions date/time values by hour, day, and so on
bucket(N, any_col) - Pseudo-randomly divides rows across N buckets
truncate(L, string_col) - Truncates a string value to length L
truncate(W, numeric_col) - Truncates numbers to width W; for example truncate(100, 314) produces 300


INSERT INTO logs VALUES
    ('ERROR', TIMESTAMP '2023-12-25T10:31:40', 'Failed to ...'),
    ('INFO', TIMESTAMP '2023-12-25T11:14:51', 'Updating ...'),
    ('INFO', TIMESTAMP '2023-12-25T11:14:52', 'Loading ...')


SELECT
   *
from logs
WHERE level = 'ERROR' AND
    event_ts >= DATE '2023-12-25' AND
    event_ts < DATE '2023-12-26'


SELECT record_count, file_path 
FROM "fruits$files";

OPTIMIZE fruits REWRITE DATA USING BIN_PACK;


VACUUM fruits;



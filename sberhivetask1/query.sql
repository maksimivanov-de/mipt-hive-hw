USE ivanovmaks;

CREATE EXTERNAL TABLE IF NOT EXISTS logs_raw (
    ip STRING,
    `date` INT,
    request STRING,
    page_size INT,
    response INT,
    browser STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
    'input.regex' = '^(\\S+)\\t{3}([0-9]{8})[0-9]{6}\\t(\\S+)\\t([0-9]+)\\t([0-9]+)\\t(.+)$'
)
STORED AS TEXTFILE
LOCATION '/data/user_logs/user_logs_M';

CREATE EXTERNAL TABLE IF NOT EXISTS Users (
    ip STRING,
    browser STRING,
    gender STRING,
    age INT
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
    'input.regex' = '^(\\S+)\\t([^\\t]+)\\t(male|female)\\t([0-9]+)$'
)
STORED AS TEXTFILE
LOCATION '/data/user_logs/user_data_M';

CREATE EXTERNAL TABLE IF NOT EXISTS IPRegions (
    ip STRING,
    region STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
    'input.regex' = '^(\\S+)\\t(.+)$'
)
STORED AS TEXTFILE
LOCATION '/data/user_logs/ip_data_M';

CREATE EXTERNAL TABLE IF NOT EXISTS Subnets (
    ip STRING,
    mask STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
    'input.regex' = '^(\\S+)\\t(\\S+)$'
)
STORED AS TEXTFILE
LOCATION '/data/subnets/variant1';

CREATE TABLE IF NOT EXISTS Logs (
    ip STRING,
    request STRING,
    page_size INT,
    response INT,
    browser STRING
)
PARTITIONED BY (`date` INT)
STORED AS TEXTFILE;

SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.exec.max.dynamic.partitions=116;
SET hive.exec.max.dynamic.partitions.pernode=116;

INSERT OVERWRITE TABLE Logs PARTITION (`date`)
SELECT ip, request, page_size, response, browser, `date`
FROM logs_raw;

SELECT * FROM logs_raw LIMIT 10;
SELECT * FROM Users LIMIT 10;
SELECT * FROM IPRegions LIMIT 10;
SELECT * FROM Subnets LIMIT 10;
SELECT * FROM Logs LIMIT 10;

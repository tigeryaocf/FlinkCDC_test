-- 设置 Flink SQL 执行模式
SET execution.checkpointing.interval = '3s';

-- 创建客户表 CDC 数据源
CREATE TABLE mysql_customer_cdc (
  cust_id INT,
  cust_name STRING,
  cust_addr STRING,
  cust_budget INT,
  `op` STRING METADATA FROM 'op' VIRTUAL
) WITH (
  'connector' = 'mysql-cdc',
  'hostname' = 'mysql',
  'port' = '3306',
  'username' = 'root',
  'password' = 'abc123',
  'database-name' = 'testCDC',
  'table-name' = 'testCDC.tbl_customer',
  'scan.incremental.snapshot.enabled' = 'false'
);

-- 创建客户端表 CDC 数据源
CREATE TABLE mysql_client_cdc (
  clt_id INT,
  clt_name STRING,
  clt_addr STRING,
  clt_budget INT,
  `op` STRING METADATA FROM 'op' VIRTUAL
) WITH (
  'connector' = 'mysql-cdc',
  'hostname' = 'mysql',
  'port' = '3306',
  'username' = 'root',
  'password' = 'abc123',
  'database-name' = 'testCDC',
  'table-name' = 'testCDC.tbl_client',
  'scan.incremental.snapshot.enabled' = 'false'
);

-- 创建订单表 CDC 数据源
CREATE TABLE mysql_orders_cdc (
  ord_id INT,
  ord_description STRING,
  ord_amount INT,
  ord_cust_id INT,
  ord_clt_id INT,
  order_date DATE,
  order_status STRING,
  `op` STRING METADATA FROM 'op' VIRTUAL
) WITH (
  'connector' = 'mysql-cdc',
  'hostname' = 'mysql',
  'port' = '3306',
  'username' = 'root',
  'password' = 'abc123',
  'database-name' = 'testCDC',
  'table-name' = 'testCDC.tbl_orders',
  'scan.incremental.snapshot.enabled' = 'false'
);

-- 创建 Kafka 目标表（客户表）
CREATE TABLE kafka_customer_sink (
  cust_id INT,
  cust_name STRING,
  cust_addr STRING,
  cust_budget INT,
  `op` STRING
) WITH (
  'connector' = 'kafka',
  'topic' = 'tbl_customer',
  'properties.bootstrap.servers' = 'kafka:9092',
  'format' = 'json'
);

-- 创建 Kafka 目标表（客户端表）
CREATE TABLE kafka_client_sink (
  clt_id INT,
  clt_name STRING,
  clt_addr STRING,
  clt_budget INT,
  `op` STRING
) WITH (
  'connector' = 'kafka',
  'topic' = 'tbl_client',
  'properties.bootstrap.servers' = 'kafka:9092',
  'format' = 'json'
);

-- 创建 Kafka 目标表（订单表）
CREATE TABLE kafka_orders_sink (
  ord_id INT,
  ord_description STRING,
  ord_amount INT,
  ord_cust_id INT,
  ord_clt_id INT,
  order_date DATE,
  order_status STRING,
  `op` STRING
) WITH (
  'connector' = 'kafka',
  'topic' = 'tbl_orders',
  'properties.bootstrap.servers' = 'kafka:9092',
  'format' = 'json'
);

-- 插入客户表数据到 Kafka
INSERT INTO kafka_customer_sink
SELECT * FROM mysql_customer_cdc;

-- 插入客户端表数据到 Kafka
INSERT INTO kafka_client_sink
SELECT * FROM mysql_client_cdc;

-- 插入订单表数据到 Kafka
INSERT INTO kafka_orders_sink
SELECT * FROM mysql_orders_cdc;

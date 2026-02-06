FROM flink:1.13.6-scala_2.12-java8

# 复制必要的 JAR 文件到 Flink 的 lib 目录
COPY flink-jars/flink-connector-mysql-cdc-2.1.0.jar /opt/flink/lib/
COPY flink-jars/flink-connector-kafka_2.12-1.13.6.jar /opt/flink/lib/
COPY flink-jars/kafka-clients-2.8.1.jar /opt/flink/lib/

# 复制 SQL 脚本到容器中
COPY flink-sql-scripts /opt/flink/usrlib/scripts

# 启动 Flink SQL Client 并执行配置脚本
CMD ["bash", "-c", "sleep 30 && /opt/flink/bin/sql-client.sh embedded -f /opt/flink/usrlib/scripts/cdc-config.sql"]

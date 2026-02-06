#!/bin/bash

# 启动 Flink CDC 任务
/opt/flink/bin/flink run -c com.example.FlinkCDCExample /opt/flink/usrlib/flink-cdc-test-1.0-SNAPSHOT-jar-with-dependencies.jar

# 保持容器运行
tail -f /dev/null
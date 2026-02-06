package com.example;

import com.ververica.cdc.connectors.mysql.MySQLSource;
import com.ververica.cdc.connectors.mysql.table.StartupOptions;
import com.ververica.cdc.debezium.DebeziumSourceFunction;
import com.ververica.cdc.debezium.JsonDebeziumDeserializationSchema;
import org.apache.flink.api.common.serialization.SimpleStringSchema;
import org.apache.flink.streaming.api.datastream.DataStream;
import org.apache.flink.streaming.api.environment.StreamExecutionEnvironment;
import org.apache.flink.streaming.api.functions.ProcessFunction;
import org.apache.flink.streaming.connectors.kafka.FlinkKafkaProducer;
import org.apache.flink.util.Collector;
import org.apache.kafka.clients.producer.ProducerConfig;

import java.util.Properties;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FlinkCDCExample {
    public static void main(String[] args) throws Exception {
        // Create execution environment
        StreamExecutionEnvironment env = StreamExecutionEnvironment.getExecutionEnvironment();
        env.setParallelism(1);

        // Configure MySQL CDC source
        DebeziumSourceFunction<String> mysqlSource = MySQLSource.<String>builder()
                .hostname("mysql")
                .port(3306)
                .databaseList("testCDC")
                .tableList("testCDC.tbl_customer,testCDC.tbl_client,testCDC.tbl_orders")
                .username("root")
                .password("abc123")
                .startupOptions(StartupOptions.initial())
                .deserializer(new JsonDebeziumDeserializationSchema())
                .build();

        // Read MySQL change data
        DataStream<String> mysqlDataStream = env.addSource(mysqlSource);

        // Configure Kafka producer properties
        Properties kafkaProps = new Properties();
        kafkaProps.setProperty(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "kafka:9092");
        kafkaProps.setProperty(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, "org.apache.kafka.common.serialization.StringSerializer");
        kafkaProps.setProperty(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, "org.apache.kafka.common.serialization.StringSerializer");

        // Extract table name from CDC message
        DataStream<String> customerStream = mysqlDataStream.filter(record -> extractTableName(record).equals("tbl_customer"));
        DataStream<String> clientStream = mysqlDataStream.filter(record -> extractTableName(record).equals("tbl_client"));
        DataStream<String> ordersStream = mysqlDataStream.filter(record -> extractTableName(record).equals("tbl_orders"));

        // Send data to corresponding Kafka topics
        customerStream.addSink(new FlinkKafkaProducer<>("tbl_customer", new SimpleStringSchema(), kafkaProps));
        clientStream.addSink(new FlinkKafkaProducer<>("tbl_client", new SimpleStringSchema(), kafkaProps));
        ordersStream.addSink(new FlinkKafkaProducer<>("tbl_orders", new SimpleStringSchema(), kafkaProps));

        // Execute the task
        env.execute("Flink CDC MySQL to Kafka");
    }

    // Extract table name from CDC message
    private static String extractTableName(String record) {
        Pattern pattern = Pattern.compile("\\\"table\\\":\\\"([^\\\"]+)\\\"");
        Matcher matcher = pattern.matcher(record);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return "";
    }
}
-- 创建数据库（如果不存在）
CREATE DATABASE IF NOT EXISTS testCDC CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE testCDC;

-- 1. 客户表 tbl_customer
CREATE TABLE IF NOT EXISTS `tbl_customer` (
  `cust_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `cust_name` VARCHAR(30) NOT NULL COMMENT '客户姓名',
  `cust_addr` VARCHAR(30) DEFAULT '' COMMENT '客户地址',
  `cust_budget` INT DEFAULT 0 COMMENT '客户预算金额'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客户信息表';

-- 2. 客户表 tbl_client
CREATE TABLE IF NOT EXISTS `tbl_client` (
  `clt_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `clt_name` VARCHAR(30) NOT NULL COMMENT '客户名称（客户端）',
  `clt_addr` VARCHAR(30) DEFAULT '' COMMENT '客户地址（客户端）',
  `clt_budget` INT DEFAULT 0 COMMENT '客户预算金额（客户端）'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客户端信息表';

-- 3. 订单表 tbl_orders
CREATE TABLE IF NOT EXISTS `tbl_orders` (
  `ord_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `ord_description` VARCHAR(30) DEFAULT '' COMMENT '订单描述',
  `ord_amount` INT DEFAULT 0 COMMENT '订单金额',
  `ord_cust_id` INT NOT NULL COMMENT '关联客户表 cust_id',
  `ord_clt_id` INT NOT NULL COMMENT '关联客户端表 clt_id',
  `order_date` DATE COMMENT '订单日期',
  `order_status` VARCHAR(10) DEFAULT '' COMMENT '订单状态（如：待支付、已完成）',
  CONSTRAINT `fk_orders_cust_id` FOREIGN KEY (`ord_cust_id`) REFERENCES `tbl_customer` (`cust_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_orders_clt_id` FOREIGN KEY (`ord_clt_id`) REFERENCES `tbl_client` (`clt_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单信息表';

-- 添加索引优化
ALTER TABLE `tbl_orders` ADD INDEX `idx_orders_cust_id` (`ord_cust_id`);
ALTER TABLE `tbl_orders` ADD INDEX `idx_orders_clt_id` (`ord_clt_id`);

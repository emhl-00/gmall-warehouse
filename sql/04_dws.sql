-- 04 DWS 层建表语句（从 Hive Metastore 导出，与线上一致）
-- 执行前请确认已创建 gmall 库：CREATE DATABASE IF NOT EXISTS gmall;
USE gmall;

CREATE EXTERNAL TABLE `dws_trade_province_order_1d`(
  `province_id` string COMMENT '省份ID', 
  `province_name` string COMMENT '省份名称', 
  `area_code` string COMMENT '地区编码', 
  `iso_code` string COMMENT '旧版国际标准地区编码', 
  `iso_3166_2` string COMMENT '新版国际标准地区编码', 
  `order_count_1d` bigint COMMENT '最近1日下单次数', 
  `order_original_amount_1d` decimal(16,2) COMMENT '最近1日下单原始金额', 
  `activity_reduce_amount_1d` decimal(16,2) COMMENT '最近1日下单活动优惠金额', 
  `coupon_reduce_amount_1d` decimal(16,2) COMMENT '最近1日下单优惠券优惠金额', 
  `order_total_amount_1d` decimal(16,2) COMMENT '最近1日下单最终金额')
COMMENT '交易域省份粒度订单最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_province_order_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796725375')

CREATE EXTERNAL TABLE `dws_trade_province_order_nd`(
  `province_id` string COMMENT '省份ID', 
  `province_name` string COMMENT '省份名称', 
  `area_code` string COMMENT '地区编码', 
  `iso_code` string COMMENT '旧版国际标准地区编码', 
  `iso_3166_2` string COMMENT '新版国际标准地区编码', 
  `order_count_7d` bigint COMMENT '最近7日下单次数', 
  `order_original_amount_7d` decimal(16,2) COMMENT '最近7日下单原始金额', 
  `activity_reduce_amount_7d` decimal(16,2) COMMENT '最近7日下单活动优惠金额', 
  `coupon_reduce_amount_7d` decimal(16,2) COMMENT '最近7日下单优惠券优惠金额', 
  `order_total_amount_7d` decimal(16,2) COMMENT '最近7日下单最终金额', 
  `order_count_30d` bigint COMMENT '最近30日下单次数', 
  `order_original_amount_30d` decimal(16,2) COMMENT '最近30日下单原始金额', 
  `activity_reduce_amount_30d` decimal(16,2) COMMENT '最近30日下单活动优惠金额', 
  `coupon_reduce_amount_30d` decimal(16,2) COMMENT '最近30日下单优惠券优惠金额', 
  `order_total_amount_30d` decimal(16,2) COMMENT '最近30日下单最终金额')
COMMENT '交易域省份粒度订单最近n日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_province_order_nd'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796725219')

CREATE EXTERNAL TABLE `dws_trade_user_cart_add_1d`(
  `user_id` string COMMENT '用户ID', 
  `cart_add_count_1d` bigint COMMENT '最近1日加购次数', 
  `cart_add_num_1d` bigint COMMENT '最近1日加购商品件数')
COMMENT '交易域用户粒度加购最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_user_cart_add_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796727246')

CREATE EXTERNAL TABLE `dws_trade_user_order_1d`(
  `user_id` string COMMENT '用户ID', 
  `order_count_1d` bigint COMMENT '最近1日下单次数', 
  `order_num_1d` bigint COMMENT '最近1日下单商品件数', 
  `order_original_amount_1d` decimal(16,2) COMMENT '最近1日下单原始金额', 
  `activity_reduce_amount_1d` decimal(16,2) COMMENT '最近1日下单活动优惠金额', 
  `coupon_reduce_amount_1d` decimal(16,2) COMMENT '最近1日下单优惠券优惠金额', 
  `order_total_amount_1d` decimal(16,2) COMMENT '最近1日下单最终金额')
COMMENT '交易域用户粒度订单最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_user_order_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796727096')

CREATE EXTERNAL TABLE `dws_trade_user_payment_1d`(
  `user_id` string COMMENT '用户ID', 
  `payment_count_1d` bigint COMMENT '最近1日支付次数', 
  `payment_num_1d` bigint COMMENT '最近1日支付商品件数', 
  `payment_amount_1d` decimal(16,2) COMMENT '最近1日支付金额')
COMMENT '交易域用户粒度支付最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_user_payment_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796727325')

CREATE EXTERNAL TABLE `dws_trade_user_sku_order_1d`(
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `sku_name` string COMMENT 'SKU名称', 
  `category1_id` string COMMENT '一级品类ID', 
  `category1_name` string COMMENT '一级品类名称', 
  `category2_id` string COMMENT '二级品类ID', 
  `category2_name` string COMMENT '二级品类名称', 
  `category3_id` string COMMENT '三级品类ID', 
  `category3_name` string COMMENT '三级品类名称', 
  `tm_id` string COMMENT '品牌ID', 
  `tm_name` string COMMENT '品牌名称', 
  `order_count_1d` bigint COMMENT '最近1日下单次数', 
  `order_num_1d` bigint COMMENT '最近1日下单件数', 
  `order_original_amount_1d` decimal(16,2) COMMENT '最近1日下单原始金额', 
  `activity_reduce_amount_1d` decimal(16,2) COMMENT '最近1日活动优惠金额', 
  `coupon_reduce_amount_1d` decimal(16,2) COMMENT '最近1日优惠券优惠金额', 
  `order_total_amount_1d` decimal(16,2) COMMENT '最近1日下单最终金额')
COMMENT '交易域用户商品粒度订单最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_user_sku_order_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796724777')

CREATE EXTERNAL TABLE `dws_trade_user_sku_order_nd`(
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `sku_name` string COMMENT 'SKU名称', 
  `category1_id` string COMMENT '一级品类ID', 
  `category1_name` string COMMENT '一级品类名称', 
  `category2_id` string COMMENT '二级品类ID', 
  `category2_name` string COMMENT '二级品类名称', 
  `category3_id` string COMMENT '三级品类ID', 
  `category3_name` string COMMENT '三级品类名称', 
  `tm_id` string COMMENT '品牌ID', 
  `tm_name` string COMMENT '品牌名称', 
  `order_count_7d` string COMMENT '最近7日下单次数', 
  `order_num_7d` bigint COMMENT '最近7日下单件数', 
  `order_original_amount_7d` decimal(16,2) COMMENT '最近7日下单原始金额', 
  `activity_reduce_amount_7d` decimal(16,2) COMMENT '最近7日活动优惠金额', 
  `coupon_reduce_amount_7d` decimal(16,2) COMMENT '最近7日优惠券优惠金额', 
  `order_total_amount_7d` decimal(16,2) COMMENT '最近7日下单最终金额', 
  `order_count_30d` bigint COMMENT '最近30日下单次数', 
  `order_num_30d` bigint COMMENT '最近30日下单件数', 
  `order_original_amount_30d` decimal(16,2) COMMENT '最近30日下单原始金额', 
  `activity_reduce_amount_30d` decimal(16,2) COMMENT '最近30日活动优惠金额', 
  `coupon_reduce_amount_30d` decimal(16,2) COMMENT '最近30日优惠券优惠金额', 
  `order_total_amount_30d` decimal(16,2) COMMENT '最近30日下单最终金额')
COMMENT '交易域用户商品粒度订单最近n日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_trade_user_sku_order_nd'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796727915')

CREATE EXTERNAL TABLE `dws_traffic_page_visitor_page_view_1d`(
  `mid_id` string COMMENT '访客ID', 
  `brand` string COMMENT '手机品牌', 
  `model` string COMMENT '手机型号', 
  `operate_system` string COMMENT '操作系统', 
  `page_id` string COMMENT '页面ID', 
  `during_time_1d` bigint COMMENT '最近1日浏览时长', 
  `view_count_1d` bigint COMMENT '最近1日访问次数')
COMMENT '流量域访客页面粒度页面浏览最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_traffic_page_visitor_page_view_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796725082')

CREATE EXTERNAL TABLE `dws_traffic_session_page_view_1d`(
  `session_id` string COMMENT '会话ID', 
  `mid_id` string COMMENT '设备ID', 
  `brand` string COMMENT '手机品牌', 
  `model` string COMMENT '手机型号', 
  `operate_system` string COMMENT '操作系统', 
  `version_code` string COMMENT 'APP版本号', 
  `channel` string COMMENT '渠道', 
  `during_time_1d` bigint COMMENT '最近1日浏览时长', 
  `page_count_1d` bigint COMMENT '最近1日浏览页面数')
COMMENT '流量域会话粒度页面浏览最近1日汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_traffic_session_page_view_1d'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796725877')

CREATE EXTERNAL TABLE `dws_user_user_login_td`(
  `user_id` string COMMENT '用户ID', 
  `login_date_last` string COMMENT '历史至今末次登录日期', 
  `login_date_first` string COMMENT '历史至今首次登录日期', 
  `login_count_td` bigint COMMENT '历史至今累计登录次数')
COMMENT '用户域用户粒度登录历史至今汇总表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dws/dws_user_user_login_td'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796725579')

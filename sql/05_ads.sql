-- 05 ADS 层建表语句（从 Hive Metastore 导出，与线上一致）
-- 执行前请确认已创建 gmall 库：CREATE DATABASE IF NOT EXISTS gmall;
USE gmall;

CREATE EXTERNAL TABLE `ads_order_by_province`(
  `dt` string COMMENT '统计日期', 
  `recent_days` bigint COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天', 
  `province_id` string COMMENT '省份ID', 
  `province_name` string COMMENT '省份名称', 
  `area_code` string COMMENT '地区编码', 
  `iso_code` string COMMENT '旧版国际标准地区编码，供可视化使用', 
  `iso_code_3166_2` string COMMENT '新版国际标准地区编码，供可视化使用', 
  `order_count` bigint COMMENT '订单数', 
  `order_total_amount` decimal(16,2) COMMENT '订单金额')
COMMENT '各省份交易统计'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ads/ads_order_by_province'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1797247273')

CREATE EXTERNAL TABLE `ads_order_stats_by_cate`(
  `dt` string COMMENT '统计日期', 
  `recent_days` bigint COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天', 
  `category1_id` string COMMENT '一级品类ID', 
  `category1_name` string COMMENT '一级品类名称', 
  `category2_id` string COMMENT '二级品类ID', 
  `category2_name` string COMMENT '二级品类名称', 
  `category3_id` string COMMENT '三级品类ID', 
  `category3_name` string COMMENT '三级品类名称', 
  `order_count` bigint COMMENT '下单数', 
  `order_user_count` bigint COMMENT '下单人数')
COMMENT '各品类商品下单统计'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ads/ads_order_stats_by_cate'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1797247278')

CREATE EXTERNAL TABLE `ads_order_stats_by_tm`(
  `dt` string COMMENT '统计日期', 
  `recent_days` bigint COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天', 
  `tm_id` string COMMENT '品牌ID', 
  `tm_name` string COMMENT '品牌名称', 
  `order_count` bigint COMMENT '下单数', 
  `order_user_count` bigint COMMENT '下单人数')
COMMENT '各品牌商品下单统计'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ads/ads_order_stats_by_tm'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1797247282')

CREATE EXTERNAL TABLE `ads_traffic_stats_by_channel`(
  `dt` string COMMENT '统计日期', 
  `recent_days` bigint COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天', 
  `channel` string COMMENT '渠道', 
  `uv_count` bigint COMMENT '访客人数', 
  `avg_duration_sec` bigint COMMENT '会话平均停留时长，单位为秒', 
  `avg_page_count` bigint COMMENT '会话平均浏览页面数', 
  `sv_count` bigint COMMENT '会话数', 
  `bounce_rate` decimal(16,2) COMMENT '跳出率')
COMMENT '各渠道流量统计'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ads/ads_traffic_stats_by_channel'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1797247286')

CREATE EXTERNAL TABLE `ads_user_action`(
  `dt` string COMMENT '统计日期', 
  `home_count` bigint COMMENT '浏览首页人数', 
  `good_detail_count` bigint COMMENT '浏览商品详情页人数', 
  `cart_count` bigint COMMENT '加购人数', 
  `order_count` bigint COMMENT '下单人数', 
  `payment_count` bigint COMMENT '支付人数')
COMMENT '用户行为漏斗分析'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ads/ads_user_action'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1797247294')

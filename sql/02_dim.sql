-- 02 DIM 层建表语句（从 Hive Metastore 导出，与线上一致）
-- 执行前请确认已创建 gmall 库：CREATE DATABASE IF NOT EXISTS gmall;
USE gmall;

CREATE EXTERNAL TABLE `dim_activity_full`(
  `activity_rule_id` string COMMENT '活动规则ID', 
  `activity_id` string COMMENT '活动ID', 
  `activity_name` string COMMENT '活动名称', 
  `activity_type_code` string COMMENT '活动类型编码', 
  `activity_type_name` string COMMENT '活动类型名称', 
  `activity_desc` string COMMENT '活动描述', 
  `start_time` string COMMENT '开始时间', 
  `end_time` string COMMENT '结束时间', 
  `create_time` string COMMENT '创建时间', 
  `condition_amount` decimal(16,2) COMMENT '满减金额', 
  `condition_num` bigint COMMENT '满减件数', 
  `benefit_amount` decimal(16,2) COMMENT '优惠金额', 
  `benefit_discount` decimal(16,2) COMMENT '优惠折扣', 
  `benefit_rule` string COMMENT '优惠规则', 
  `benefit_level` string COMMENT '优惠级别')
COMMENT '活动维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_activity_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796109720')

CREATE EXTERNAL TABLE `dim_coupon_full`(
  `id` string COMMENT '优惠券编号', 
  `coupon_name` string COMMENT '优惠券名称', 
  `coupon_type_code` string COMMENT '优惠券类型编码', 
  `coupon_type_name` string COMMENT '优惠券类型名称', 
  `condition_amount` decimal(16,2) COMMENT '满额数', 
  `condition_num` bigint COMMENT '满件数', 
  `activity_id` string COMMENT '活动编号', 
  `benefit_amount` decimal(16,2) COMMENT '减免金额', 
  `benefit_discount` decimal(16,2) COMMENT '折扣', 
  `benefit_rule` string COMMENT '优惠规则:满元*减*元，满*件打*折', 
  `create_time` string COMMENT '创建时间', 
  `range_type_code` string COMMENT '优惠范围类型编码', 
  `range_type_name` string COMMENT '优惠范围类型名称', 
  `limit_num` bigint COMMENT '最多领取次数', 
  `taken_count` bigint COMMENT '已领取次数', 
  `start_time` string COMMENT '可以领取的开始时间', 
  `end_time` string COMMENT '可以领取的结束时间', 
  `operate_time` string COMMENT '修改时间', 
  `expire_time` string COMMENT '过期时间')
COMMENT '优惠券维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_coupon_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796108436')

CREATE EXTERNAL TABLE `dim_date`(
  `date_id` string COMMENT '日期ID', 
  `week_id` string COMMENT '周ID,一年中的第几周', 
  `week_day` string COMMENT '周几', 
  `day` string COMMENT '每月的第几天', 
  `month` string COMMENT '一年中的第几月', 
  `quarter` string COMMENT '一年中的第几季度', 
  `year` string COMMENT '年份', 
  `is_workday` string COMMENT '是否是工作日', 
  `holiday_id` string COMMENT '节假日')
COMMENT '日期维度表'
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_date'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796116715')

CREATE EXTERNAL TABLE `dim_promotion_pos_full`(
  `id` string COMMENT '营销坑位ID', 
  `pos_location` string COMMENT '营销坑位位置', 
  `pos_type` string COMMENT '营销坑位类型 ', 
  `promotion_type` string COMMENT '营销类型', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '营销坑位维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_promotion_pos_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796110049')

CREATE EXTERNAL TABLE `dim_promotion_refer_full`(
  `id` string COMMENT '营销渠道ID', 
  `refer_name` string COMMENT '营销渠道名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '营销渠道维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_promotion_refer_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796110089')

CREATE EXTERNAL TABLE `dim_province_full`(
  `id` string COMMENT '省份ID', 
  `province_name` string COMMENT '省份名称', 
  `area_code` string COMMENT '地区编码', 
  `iso_code` string COMMENT '旧版国际标准地区编码，供可视化使用', 
  `iso_3166_2` string COMMENT '新版国际标准地区编码，供可视化使用', 
  `region_id` string COMMENT '地区ID', 
  `region_name` string COMMENT '地区名称')
COMMENT '地区维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_province_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796109873')

CREATE EXTERNAL TABLE `dim_sku_full`(
  `id` string COMMENT 'SKU_ID', 
  `price` decimal(16,2) COMMENT '商品价格', 
  `sku_name` string COMMENT '商品名称', 
  `sku_desc` string COMMENT '商品描述', 
  `weight` decimal(16,2) COMMENT '重量', 
  `is_sale` boolean COMMENT '是否在售', 
  `spu_id` string COMMENT 'SPU编号', 
  `spu_name` string COMMENT 'SPU名称', 
  `category3_id` string COMMENT '三级品类ID', 
  `category3_name` string COMMENT '三级品类名称', 
  `category2_id` string COMMENT '二级品类id', 
  `category2_name` string COMMENT '二级品类名称', 
  `category1_id` string COMMENT '一级品类ID', 
  `category1_name` string COMMENT '一级品类名称', 
  `tm_id` string COMMENT '品牌ID', 
  `tm_name` string COMMENT '品牌名称', 
  `sku_attr_values` array<struct<attr_id:string,value_id:string,attr_name:string,value_name:string>> COMMENT '平台属性', 
  `sku_sale_attr_values` array<struct<sale_attr_id:string,sale_attr_value_id:string,sale_attr_name:string,sale_attr_value_name:string>> COMMENT '销售属性', 
  `create_time` string COMMENT '创建时间')
COMMENT '商品维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_sku_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796094960')

CREATE EXTERNAL TABLE `dim_user_zip`(
  `id` string COMMENT '用户ID', 
  `name` string COMMENT '用户姓名', 
  `phone_num` string COMMENT '手机号码', 
  `email` string COMMENT '邮箱', 
  `user_level` string COMMENT '用户等级', 
  `birthday` string COMMENT '生日', 
  `gender` string COMMENT '性别', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '操作时间', 
  `start_date` string COMMENT '开始日期', 
  `end_date` string COMMENT '结束日期')
COMMENT '用户维度表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dim/dim_user_zip'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796116862')

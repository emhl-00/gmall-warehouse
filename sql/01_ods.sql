-- 01 ODS 层建表语句（从 Hive Metastore 导出，与线上一致）
-- 执行前请确认已创建 gmall 库：CREATE DATABASE IF NOT EXISTS gmall;
USE gmall;

CREATE EXTERNAL TABLE `ods_activity_info_full`(
  `id` string COMMENT '活动id', 
  `activity_name` string COMMENT '活动名称', 
  `activity_type` string COMMENT '活动类型', 
  `activity_desc` string COMMENT '活动描述', 
  `start_time` string COMMENT '开始时间', 
  `end_time` string COMMENT '结束时间', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '活动信息表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_activity_info_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674197')

CREATE EXTERNAL TABLE `ods_activity_rule_full`(
  `id` string COMMENT '编号', 
  `activity_id` string COMMENT '活动ID', 
  `activity_type` string COMMENT '活动类型', 
  `condition_amount` decimal(16,2) COMMENT '满减金额', 
  `condition_num` bigint COMMENT '满减件数', 
  `benefit_amount` decimal(16,2) COMMENT '优惠金额', 
  `benefit_discount` decimal(16,2) COMMENT '优惠折扣', 
  `benefit_level` string COMMENT '优惠级别', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '活动规则表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_activity_rule_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674197')

CREATE EXTERNAL TABLE `ods_base_category1_full`(
  `id` string COMMENT '编号', 
  `name` string COMMENT '分类名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '一级品类表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_category1_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674197')

CREATE EXTERNAL TABLE `ods_base_category2_full`(
  `id` string COMMENT '编号', 
  `name` string COMMENT '二级分类名称', 
  `category1_id` string COMMENT '一级分类编号', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '二级品类表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_category2_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674197')

CREATE EXTERNAL TABLE `ods_base_category3_full`(
  `id` string COMMENT '编号', 
  `name` string COMMENT '三级分类名称', 
  `category2_id` string COMMENT '二级分类编号', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '三级品类表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_category3_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674197')

CREATE EXTERNAL TABLE `ods_base_dic_full`(
  `dic_code` string COMMENT '编号', 
  `dic_name` string COMMENT '编码名称', 
  `parent_code` string COMMENT '父编号', 
  `create_time` string COMMENT '创建日期', 
  `operate_time` string COMMENT '修改日期')
COMMENT '编码字典表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_dic_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_base_province_full`(
  `id` string COMMENT '编号', 
  `name` string COMMENT '省份名称', 
  `region_id` string COMMENT '地区ID', 
  `area_code` string COMMENT '地区编码', 
  `iso_code` string COMMENT '旧版国际标准地区编码，供可视化使用', 
  `iso_3166_2` string COMMENT '新版国际标准地区编码，供可视化使用', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '省份表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_province_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_base_region_full`(
  `id` string COMMENT '地区ID', 
  `region_name` string COMMENT '地区名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '地区表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_region_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_base_trademark_full`(
  `id` string COMMENT '编号', 
  `tm_name` string COMMENT '品牌名称', 
  `logo_url` string COMMENT '品牌LOGO的图片路径', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '品牌表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_base_trademark_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_cart_info_full`(
  `id` string COMMENT '编号', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `cart_price` decimal(16,2) COMMENT '放入购物车时价格', 
  `sku_num` bigint COMMENT '数量', 
  `img_url` bigint COMMENT '商品图片地址', 
  `sku_name` string COMMENT 'SKU名称 (冗余)', 
  `is_checked` string COMMENT '是否被选中', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间', 
  `is_ordered` string COMMENT '是否已经下单', 
  `order_time` string COMMENT '下单时间')
COMMENT '购物车全量表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_cart_info_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_cart_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,user_id:string,sku_id:string,cart_price:decimal(16,2),sku_num:bigint,img_url:string,sku_name:string,is_checked:string,create_time:string,operate_time:string,is_ordered:string,order_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '购物车增量表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_cart_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_comment_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,user_id:string,nick_name:string,head_img:string,sku_id:string,spu_id:string,order_id:string,appraise:string,comment_txt:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '评论表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_comment_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_coupon_info_full`(
  `id` string COMMENT '购物券编号', 
  `coupon_name` string COMMENT '购物券名称', 
  `coupon_type` string COMMENT '购物券类型 1 现金券 2 折扣券 3 满减券 4 满件打折券', 
  `condition_amount` decimal(16,2) COMMENT '满额数', 
  `condition_num` bigint COMMENT '满件数', 
  `activity_id` string COMMENT '活动编号', 
  `benefit_amount` decimal(16,2) COMMENT '减免金额', 
  `benefit_discount` decimal(16,2) COMMENT '折扣', 
  `create_time` string COMMENT '创建时间', 
  `range_type` string COMMENT '范围类型 1、商品(SPUID) 2、品类(三级品类id) 3、品牌', 
  `limit_num` bigint COMMENT '最多领用次数', 
  `taken_count` bigint COMMENT '已领用次数', 
  `start_time` string COMMENT '可以领取的开始时间', 
  `end_time` string COMMENT '可以领取的结束时间', 
  `operate_time` string COMMENT '修改时间', 
  `expire_time` string COMMENT '过期时间', 
  `range_desc` string COMMENT '范围描述')
COMMENT '优惠券信息表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_coupon_info_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674198')

CREATE EXTERNAL TABLE `ods_coupon_use_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,coupon_id:string,user_id:string,order_id:string,coupon_status:string,get_time:string,using_time:string,used_time:string,expire_time:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '优惠券领用表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_coupon_use_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_favor_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,user_id:string,sku_id:string,spu_id:string,is_cancel:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '收藏表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_favor_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_log_inc`(
  `common` struct<ar:string,ba:string,ch:string,is_new:string,md:string,mid:string,os:string,sid:string,uid:string,vc:string> COMMENT 'from deserializer', 
  `page` struct<during_time:string,item:string,item_type:string,last_page_id:string,page_id:string,from_pos_id:string,from_pos_seq:string,refer_id:string> COMMENT 'from deserializer', 
  `actions` array<struct<action_id:string,item:string,item_type:string,ts:bigint>> COMMENT 'from deserializer', 
  `displays` array<struct<display_type:string,item:string,item_type:string,pos_seq:string,pos_id:string>> COMMENT 'from deserializer', 
  `start` struct<entry:string,first_open:bigint,loading_time:bigint,open_ad_id:bigint,open_ad_ms:bigint,open_ad_skip_ms:bigint> COMMENT 'from deserializer', 
  `err` struct<error_code:bigint,msg:string> COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer')
COMMENT '活动信息表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_log_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795435756')

CREATE EXTERNAL TABLE `ods_order_detail_activity_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,order_id:string,order_detail_id:string,activity_id:string,activity_rule_id:string,sku_id:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '订单明细活动关联表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_detail_activity_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_order_detail_coupon_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,order_id:string,order_detail_id:string,coupon_id:string,coupon_use_id:string,sku_id:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '订单明细优惠券关联表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_detail_coupon_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_order_detail_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,order_id:string,sku_id:string,sku_name:string,img_url:string,order_price:decimal(16,2),sku_num:bigint,create_time:string,source_type:string,source_id:string,split_total_amount:decimal(16,2),split_activity_amount:decimal(16,2),split_coupon_amount:decimal(16,2),operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '订单明细表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_detail_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_order_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,consignee:string,consignee_tel:string,total_amount:decimal(16,2),order_status:string,user_id:string,payment_way:string,delivery_address:string,order_comment:string,out_trade_no:string,trade_body:string,create_time:string,operate_time:string,expire_time:string,process_status:string,tracking_no:string,parent_order_id:string,img_url:string,province_id:string,activity_reduce_amount:decimal(16,2),coupon_reduce_amount:decimal(16,2),original_total_amount:decimal(16,2),freight_fee:decimal(16,2),freight_fee_reduce:decimal(16,2),refundable_time:decimal(16,2)> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '订单表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_order_refund_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,user_id:string,order_id:string,sku_id:string,refund_type:string,refund_num:bigint,refund_amount:decimal(16,2),refund_reason_type:string,refund_reason_txt:string,refund_status:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '退单表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_refund_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674200')

CREATE EXTERNAL TABLE `ods_order_status_log_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,order_id:string,order_status:string,create_time:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '订单状态流水表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_order_status_log_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674201')

CREATE EXTERNAL TABLE `ods_payment_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,out_trade_no:string,order_id:string,user_id:string,payment_type:string,trade_no:string,total_amount:decimal(16,2),subject:string,payment_status:string,create_time:string,callback_time:string,callback_content:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '支付表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_payment_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674201')

CREATE EXTERNAL TABLE `ods_promotion_pos_full`(
  `id` string COMMENT '营销坑位ID', 
  `pos_location` string COMMENT '营销坑位位置', 
  `pos_type` string COMMENT '营销坑位类型：banner,宫格,列表,瀑布', 
  `promotion_type` string COMMENT '营销类型：算法、固定、搜索', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '营销坑位表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_promotion_pos_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_promotion_refer_full`(
  `id` string COMMENT '外部营销渠道ID', 
  `refer_name` string COMMENT '外部营销渠道名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '营销渠道表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_promotion_refer_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_refund_payment_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,out_trade_no:string,order_id:string,sku_id:string,payment_type:string,trade_no:string,total_amount:decimal(16,2),subject:string,refund_status:string,create_time:string,callback_time:string,callback_content:string,operate_time:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '退款表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_refund_payment_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674201')

CREATE EXTERNAL TABLE `ods_sku_attr_value_full`(
  `id` string COMMENT '编号', 
  `attr_id` string COMMENT '平台属性ID', 
  `value_id` string COMMENT '平台属性值ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `attr_name` string COMMENT '平台属性名称', 
  `value_name` string COMMENT '平台属性值名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '商品平台属性表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_sku_attr_value_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_sku_info_full`(
  `id` string COMMENT 'SKU_ID', 
  `spu_id` string COMMENT 'SPU_ID', 
  `price` decimal(16,2) COMMENT '价格', 
  `sku_name` string COMMENT 'SKU名称', 
  `sku_desc` string COMMENT 'SKU规格描述', 
  `weight` decimal(16,2) COMMENT '重量', 
  `tm_id` string COMMENT '品牌ID', 
  `category3_id` string COMMENT '三级品类ID', 
  `sku_default_img` string COMMENT '默认显示图片地址', 
  `is_sale` string COMMENT '是否在售', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '商品表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_sku_info_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_sku_sale_attr_value_full`(
  `id` string COMMENT '编号', 
  `sku_id` string COMMENT 'SKU_ID', 
  `spu_id` string COMMENT 'SPU_ID', 
  `sale_attr_value_id` string COMMENT '销售属性值ID', 
  `sale_attr_id` string COMMENT '销售属性ID', 
  `sale_attr_name` string COMMENT '销售属性名称', 
  `sale_attr_value_name` string COMMENT '销售属性值名称', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT '商品销售属性值表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_sku_sale_attr_value_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_spu_info_full`(
  `id` string COMMENT 'SPU_ID', 
  `spu_name` string COMMENT 'SPU名称', 
  `description` string COMMENT '描述信息', 
  `category3_id` string COMMENT '三级品类ID', 
  `tm_id` string COMMENT '品牌ID', 
  `create_time` string COMMENT '创建时间', 
  `operate_time` string COMMENT '修改时间')
COMMENT 'SPU表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe' 
WITH SERDEPROPERTIES ( 
  'field.delim'='\t', 
  'serialization.format'='\t', 
  'serialization.null.format'='') 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_spu_info_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674199')

CREATE EXTERNAL TABLE `ods_user_info_inc`(
  `type` string COMMENT 'from deserializer', 
  `ts` bigint COMMENT 'from deserializer', 
  `data` struct<id:string,login_name:string,nick_name:string,passwd:string,name:string,phone_num:string,email:string,head_img:string,user_level:string,birthday:string,gender:string,create_time:string,operate_time:string,status:string> COMMENT 'from deserializer', 
  `old` map<string,string> COMMENT 'from deserializer')
COMMENT '用户表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.serde2.JsonSerDe' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.mapred.TextInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/ods/ods_user_info_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'compression.codec'='org.apache.hadoop.io.compress.GzipCodec', 
  'transient_lastDdlTime'='1795674201')

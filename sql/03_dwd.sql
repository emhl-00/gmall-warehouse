-- 03 DWD 层建表语句（从 Hive Metastore 导出，与线上一致）
-- 执行前请确认已创建 gmall 库：CREATE DATABASE IF NOT EXISTS gmall;
USE gmall;

CREATE EXTERNAL TABLE `dwd_interaction_favor_add_inc`(
  `id` string COMMENT '编号', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `date_id` string COMMENT '日期ID', 
  `create_time` string COMMENT '收藏时间')
COMMENT '互动域收藏商品事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_interaction_favor_add_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796650128')

CREATE EXTERNAL TABLE `dwd_tool_coupon_used_inc`(
  `id` string COMMENT '编号', 
  `coupon_id` string COMMENT '优惠券ID', 
  `user_id` string COMMENT '用户ID', 
  `order_id` string COMMENT '订单ID', 
  `date_id` string COMMENT '日期ID', 
  `payment_time` string COMMENT '使用(支付)时间')
COMMENT '优惠券使用（支付）事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_tool_coupon_used_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796649994')

CREATE EXTERNAL TABLE `dwd_trade_cart_add_inc`(
  `id` string COMMENT '编号', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `date_id` string COMMENT '日期ID', 
  `create_time` string COMMENT '加购时间', 
  `sku_num` bigint COMMENT '加购物车件数')
COMMENT '交易域加购事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_trade_cart_add_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796617293')

CREATE EXTERNAL TABLE `dwd_trade_cart_full`(
  `id` string COMMENT '编号', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `sku_name` string COMMENT '商品名称', 
  `sku_num` bigint COMMENT '现存商品件数')
COMMENT '交易域购物车周期快照事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_trade_cart_full'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796648920')

CREATE EXTERNAL TABLE `dwd_trade_order_detail_inc`(
  `id` string COMMENT '编号', 
  `order_id` string COMMENT '订单ID', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT '商品ID', 
  `province_id` string COMMENT '省份ID', 
  `activity_id` string COMMENT '参与活动ID', 
  `activity_rule_id` string COMMENT '参与活动规则ID', 
  `coupon_id` string COMMENT '使用优惠券ID', 
  `date_id` string COMMENT '下单日期ID', 
  `create_time` string COMMENT '下单时间', 
  `sku_num` bigint COMMENT '商品数量', 
  `split_original_amount` decimal(16,2) COMMENT '原始价格', 
  `split_activity_amount` decimal(16,2) COMMENT '活动优惠分摊', 
  `split_coupon_amount` decimal(16,2) COMMENT '优惠券优惠分摊', 
  `split_total_amount` decimal(16,2) COMMENT '最终价格分摊')
COMMENT '交易域下单事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_trade_order_detail_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796635135')

CREATE EXTERNAL TABLE `dwd_trade_pay_detail_suc_inc`(
  `id` string COMMENT '编号', 
  `order_id` string COMMENT '订单ID', 
  `user_id` string COMMENT '用户ID', 
  `sku_id` string COMMENT 'SKU_ID', 
  `province_id` string COMMENT '省份ID', 
  `activity_id` string COMMENT '参与活动ID', 
  `activity_rule_id` string COMMENT '参与活动规则ID', 
  `coupon_id` string COMMENT '使用优惠券ID', 
  `payment_type_code` string COMMENT '支付类型编码', 
  `payment_type_name` string COMMENT '支付类型名称', 
  `date_id` string COMMENT '支付日期ID', 
  `callback_time` string COMMENT '支付成功时间', 
  `sku_num` bigint COMMENT '商品数量', 
  `split_original_amount` decimal(16,2) COMMENT '应支付原始金额', 
  `split_activity_amount` decimal(16,2) COMMENT '支付活动优惠分摊', 
  `split_coupon_amount` decimal(16,2) COMMENT '支付优惠券优惠分摊', 
  `split_payment_amount` decimal(16,2) COMMENT '支付金额')
COMMENT '交易域支付成功事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_trade_pay_detail_suc_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796643636')

CREATE EXTERNAL TABLE `dwd_trade_trade_flow_acc`(
  `order_id` string COMMENT '订单ID', 
  `user_id` string COMMENT '用户ID', 
  `province_id` string COMMENT '省份ID', 
  `order_date_id` string COMMENT '下单日期ID', 
  `order_time` string COMMENT '下单时间', 
  `payment_date_id` string COMMENT '支付日期ID', 
  `payment_time` string COMMENT '支付时间', 
  `finish_date_id` string COMMENT '确认收货日期ID', 
  `finish_time` string COMMENT '确认收货时间', 
  `order_original_amount` decimal(16,2) COMMENT '下单原始价格', 
  `order_activity_amount` decimal(16,2) COMMENT '下单活动优惠分摊', 
  `order_coupon_amount` decimal(16,2) COMMENT '下单优惠券优惠分摊', 
  `order_total_amount` decimal(16,2) COMMENT '下单最终价格分摊', 
  `payment_amount` decimal(16,2) COMMENT '支付金额')
COMMENT '交易域交易流程累积快照事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_trade_trade_flow_acc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796648967')

CREATE EXTERNAL TABLE `dwd_traffic_page_view_inc`(
  `province_id` string COMMENT '省份ID', 
  `brand` string COMMENT '手机品牌', 
  `channel` string COMMENT '渠道', 
  `is_new` string COMMENT '是否首次启动', 
  `model` string COMMENT '手机型号', 
  `mid_id` string COMMENT '设备ID', 
  `operate_system` string COMMENT '操作系统', 
  `user_id` string COMMENT '会员ID', 
  `version_code` string COMMENT 'APP版本号', 
  `page_item` string COMMENT '目标ID', 
  `page_item_type` string COMMENT '目标类型', 
  `last_page_id` string COMMENT '上页ID', 
  `page_id` string COMMENT '页面ID ', 
  `from_pos_id` string COMMENT '点击坑位ID', 
  `from_pos_seq` string COMMENT '点击坑位位置', 
  `refer_id` string COMMENT '营销渠道ID', 
  `date_id` string COMMENT '日期ID', 
  `view_time` string COMMENT '跳入时间', 
  `session_id` string COMMENT '所属会话ID', 
  `during_time` bigint COMMENT '持续时间毫秒')
COMMENT '流量域页面浏览事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_traffic_page_view_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796650238')

CREATE EXTERNAL TABLE `dwd_user_login_inc`(
  `user_id` string COMMENT '用户ID', 
  `date_id` string COMMENT '日期ID', 
  `login_time` string COMMENT '登录时间', 
  `channel` string COMMENT '应用下载渠道', 
  `province_id` string COMMENT '省份ID', 
  `version_code` string COMMENT '应用版本', 
  `mid_id` string COMMENT '设备ID', 
  `brand` string COMMENT '设备品牌', 
  `model` string COMMENT '设备型号', 
  `operate_system` string COMMENT '设备操作系统')
COMMENT '用户域用户登录事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_user_login_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796650894')

CREATE EXTERNAL TABLE `dwd_user_register_inc`(
  `user_id` string COMMENT '用户ID', 
  `date_id` string COMMENT '日期ID', 
  `create_time` string COMMENT '注册时间', 
  `channel` string COMMENT '应用下载渠道', 
  `province_id` string COMMENT '省份ID', 
  `version_code` string COMMENT '应用版本', 
  `mid_id` string COMMENT '设备ID', 
  `brand` string COMMENT '设备品牌', 
  `model` string COMMENT '设备型号', 
  `operate_system` string COMMENT '设备操作系统')
COMMENT '用户域用户注册事务事实表'
PARTITIONED BY ( 
  `dt` string)
ROW FORMAT SERDE 
  'org.apache.hadoop.hive.ql.io.orc.OrcSerde' 
STORED AS INPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcInputFormat' 
OUTPUTFORMAT 
  'org.apache.hadoop.hive.ql.io.orc.OrcOutputFormat'
LOCATION
  'hdfs://n1:9000/warehouse/gmall/dwd/dwd_user_register_inc'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'orc.compress'='snappy', 
  'transient_lastDdlTime'='1796650301')

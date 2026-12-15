-- 其他表
USE gmall;

CREATE EXTERNAL TABLE `tmp_dim_date_info`(
  `date_id` string COMMENT '日', 
  `week_id` string COMMENT '周ID', 
  `week_day` string COMMENT '周几', 
  `day` string COMMENT '每月的第几天', 
  `month` string COMMENT '第几月', 
  `quarter` string COMMENT '第几季度', 
  `year` string COMMENT '年', 
  `is_workday` string COMMENT '是否是工作日', 
  `holiday_id` string COMMENT '节假日')
COMMENT '时间维度表'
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
  'hdfs://n1:9000/warehouse/gmall/tmp/tmp_dim_date_info'
TBLPROPERTIES (
  'bucketing_version'='2', 
  'transient_lastDdlTime'='1796111552')

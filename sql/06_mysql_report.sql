/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `ads_order_by_province`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ads_order_by_province` (
  `dt` date NOT NULL COMMENT '统计日期',
  `recent_days` bigint NOT NULL COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天',
  `province_id` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '省份ID',
  `province_name` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '省份名称',
  `area_code` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '地区编码',
  `iso_code` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '旧版国际标准地区编码',
  `iso_code_3166_2` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '新版国际标准地区编码',
  `order_count` bigint DEFAULT NULL COMMENT '订单数',
  `order_total_amount` decimal(16,2) DEFAULT NULL COMMENT '订单金额',
  PRIMARY KEY (`dt`,`recent_days`,`province_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 ROW_FORMAT=DYNAMIC COMMENT='各省份交易统计';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ads_order_stats_by_cate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ads_order_stats_by_cate` (
  `dt` date NOT NULL COMMENT '统计日期',
  `recent_days` bigint NOT NULL COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天',
  `category1_id` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '一级品类ID',
  `category1_name` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '一级品类名称',
  `category2_id` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '二级品类ID',
  `category2_name` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '二级品类名称',
  `category3_id` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '三级品类ID',
  `category3_name` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '三级品类名称',
  `order_count` bigint DEFAULT NULL COMMENT '下单数',
  `order_user_count` bigint DEFAULT NULL COMMENT '下单人数',
  PRIMARY KEY (`dt`,`recent_days`,`category1_id`,`category2_id`,`category3_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 ROW_FORMAT=DYNAMIC COMMENT='各品类商品下单统计';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ads_order_stats_by_tm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ads_order_stats_by_tm` (
  `dt` date NOT NULL COMMENT '统计日期',
  `recent_days` bigint NOT NULL COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天',
  `tm_id` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '品牌ID',
  `tm_name` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL COMMENT '品牌名称',
  `order_count` bigint DEFAULT NULL COMMENT '下单数',
  `order_user_count` bigint DEFAULT NULL COMMENT '下单人数',
  PRIMARY KEY (`dt`,`recent_days`,`tm_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 ROW_FORMAT=DYNAMIC COMMENT='各品牌商品下单统计';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ads_traffic_stats_by_channel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ads_traffic_stats_by_channel` (
  `dt` date NOT NULL COMMENT '统计日期',
  `recent_days` bigint NOT NULL COMMENT '最近天数,1:最近1天,7:最近7天,30:最近30天',
  `channel` varchar(16) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '渠道',
  `uv_count` bigint DEFAULT NULL COMMENT '访客人数',
  `avg_duration_sec` bigint DEFAULT NULL COMMENT '会话平均停留时长，单位为秒',
  `avg_page_count` bigint DEFAULT NULL COMMENT '会话平均浏览页面数',
  `sv_count` bigint DEFAULT NULL COMMENT '会话数',
  `bounce_rate` decimal(16,2) DEFAULT NULL COMMENT '跳出率',
  PRIMARY KEY (`dt`,`recent_days`,`channel`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 ROW_FORMAT=DYNAMIC COMMENT='各渠道流量统计';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ads_user_action`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ads_user_action` (
  `dt` date NOT NULL COMMENT '统计日期',
  `home_count` bigint DEFAULT NULL COMMENT '浏览首页人数',
  `good_detail_count` bigint DEFAULT NULL COMMENT '浏览商品详情页人数',
  `cart_count` bigint DEFAULT NULL COMMENT '加购人数',
  `order_count` bigint DEFAULT NULL COMMENT '下单人数',
  `payment_count` bigint DEFAULT NULL COMMENT '支付人数',
  PRIMARY KEY (`dt`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 ROW_FORMAT=DYNAMIC COMMENT='用户行为漏斗分析';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


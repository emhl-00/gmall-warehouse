-- ============================================================
-- FineBI 运营日报看板取数 SQL
-- 数据日期：2022-06-09，recent_days = 1
-- 报表库：MySQL gmall_report
--
-- 说明：看板在 FineBI 里直接用 ADS 表建组件，dt 和 recent_days 两个固定条件
--      用「明细过滤」（WHERE，聚合前生效），不要用「结果过滤器」（HAVING，聚合后生效）。
--      ADS 表按 recent_days = 1 / 7 / 30 各存一份快照，不加 recent_days 过滤直接求和，
--      单日金额会被放大到 4208 万（实际 228 万）。
-- ============================================================

-- ------------------------------------------------------------
-- 一、KPI（4 个）
-- ------------------------------------------------------------

-- 1) GMV：下单总金额。优惠后金额，不含运费，下单口径（非支付口径）
SELECT SUM(order_total_amount) AS gmv
FROM ads_order_by_province
WHERE dt = '2022-06-09' AND recent_days = 1;
-- 2277918.90（227.79 万）

-- 2) 订单数：订单笔数。一单只落一个省，跨行不会重复，SUM 即为全站订单笔数
--    对应 DWS 的 count(distinct order_id)
SELECT SUM(order_count) AS order_cnt
FROM ads_order_by_province
WHERE dt = '2022-06-09' AND recent_days = 1;
-- 185

-- 3) 下单商品数：订单商品明细行数（一单多商品拆多行）
--    DWS 侧是 count(*)，不是件数；真件数 sum(sku_num) 没有带到 ADS 层
SELECT SUM(order_count) AS sku_line_cnt
FROM ads_order_stats_by_tm
WHERE dt = '2022-06-09' AND recent_days = 1;
-- 376（品类表 ads_order_stats_by_cate 同口径，合计同为 376）

-- 4) 支付成功人数
SELECT payment_count
FROM ads_user_action
WHERE dt = '2022-06-09';
-- 141（该表按天一行，没有 recent_days 字段）

-- ------------------------------------------------------------
-- 二、图表（4 张）
-- ------------------------------------------------------------

-- 5) 各省份下单分布（区域地图：省份 = 维度，订单金额 = 指标）
SELECT province_name,
       order_count,
       order_total_amount
FROM ads_order_by_province
WHERE dt = '2022-06-09' AND recent_days = 1
ORDER BY order_total_amount DESC;
-- 34 行，合计 185 单 / 2,277,918.90

-- 6) 各渠道访客数（柱状图）
SELECT channel,
       uv_count,
       sv_count
FROM ads_traffic_stats_by_channel
WHERE dt = '2022-06-09' AND recent_days = 1
ORDER BY uv_count DESC;
-- 7 个渠道，uv 合计 185：Appstore 70、xiaomi 52、oppo 26、web 13、wandoujia 11、vivo 8、360 5

-- 7) 各品类下单数（饼图，取三级品类）
SELECT CONCAT(category2_name, '-', category3_name) AS category,
       order_count,
       order_user_count
FROM ads_order_stats_by_cate
WHERE dt = '2022-06-09' AND recent_days = 1
ORDER BY order_count DESC;
-- 6 行，合计 376

-- 8) 各品牌下单数（条形图，按 order_count 降序）
SELECT tm_name,
       order_count,
       order_user_count
FROM ads_order_stats_by_tm
WHERE dt = '2022-06-09' AND recent_days = 1
ORDER BY order_count DESC;
-- 10 行，合计 376

-- ------------------------------------------------------------
-- 三、用户行为（ads_user_action 是宽表：一行 5 个指标）
-- ------------------------------------------------------------

SELECT home_count,
       good_detail_count,
       cart_count,
       order_count,
       payment_count
FROM ads_user_action
WHERE dt = '2022-06-09';
-- 首页 139 / 详情页 200 / 加购 100 / 下单 155 / 支付 141

-- 宽表转竖表（要做环节-人数柱状图时用）：UNION ALL 转成两列
SELECT '浏览首页' AS stage, home_count AS user_cnt FROM ads_user_action WHERE dt = '2022-06-09'
UNION ALL SELECT '浏览商品详情', good_detail_count FROM ads_user_action WHERE dt = '2022-06-09'
UNION ALL SELECT '加购', cart_count FROM ads_user_action WHERE dt = '2022-06-09'
UNION ALL SELECT '下单', order_count FROM ads_user_action WHERE dt = '2022-06-09'
UNION ALL SELECT '支付', payment_count FROM ads_user_action WHERE dt = '2022-06-09';

-- 注：这 5 个数不是漏斗。加购 100 小于下单 155，说明存在「立即购买」路径绕过购物车；
--     首页 139 小于详情页 200，说明详情页可以从活动页、搜索、分享链接直接进入，
--     不必先经过首页。所以按并列的触达人数展示，不画漏斗图。
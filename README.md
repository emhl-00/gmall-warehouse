# gmall 电商离线数仓

基于 Hadoop 生态搭建的电商离线数仓，把分散在 MySQL 业务库和用户行为日志里的数据，按 **ODS → DIM → DWD → DWS → ADS** 五层逐级加工，最终产出可直接对接报表工具的指标表，用 DolphinScheduler 做每日 T+1 调度，再用 FineBI 把 ADS 指标表做成一屏运营日报看板。

项目在一台 16G 内存的 Windows 主机上、用 3 台 Linux 虚拟机（3.8G + 2G + 1.8G）跑通全链路，属于"资源受限条件下把完整链路做出来"的实践，不是生产规模。

---

## 一、整体数据流

```
                          ┌──────────────┐
   MySQL 业务库 ──DataX──▶ │              │
   （17 张全量表）         │              │
                          │              │
   MySQL binlog ─Maxwell─▶ Kafka ─Flume─▶ HDFS ──▶ ODS ──▶ DIM ─┐
   （业务增量）            │              │                     │
                          │              │                     ▼
   埋点日志 app.log ─Flume▶ Kafka ─Flume─▶ HDFS ──▶ ods_log_inc ─▶ DWD ──▶ DWS ──▶ ADS ──DataX──▶ MySQL
   （行为日志）                                                       (明细)  (汇总)  (指标)      gmall_report
```
                                                                                            │
                                                                                    FineBI 看板

三条采集通道：

| 通道 | 工具 | 数据 | 落地路径 |
|---|---|---|---|
| 业务全量 | DataX | 17 张维度/全量表，每日整表快照 | `/origin_data/gmall/db/<表名>_full/<dt>` |
| 业务增量 | Maxwell → Kafka → Flume | binlog 变更，13 张业务表 | `/origin_data/gmall/db/<表名>_inc/<dt>` |
| 用户日志 | Flume → Kafka → Flume | 埋点日志，5 类行为 | `/origin_data/gmall/log/topic_log/<dt>` |

数仓计算全部在 Hive 里完成，落盘在 `/warehouse/gmall/` 下，最终 5 张 ADS 表通过 DataX 导出到 MySQL 的 `gmall_report` 库供报表使用。

---

## 二、技术栈

| 组件 | 版本 | 用途 |
|---|---|---|
| Hadoop | 3.3.4 | HDFS 存储、YARN 资源调度 |
| Hive | 3.1.3 | 数仓分层建模与 SQL 计算 |
| Spark | 3.3.1 | Hive 执行引擎（`hive.execution.engine=spark`） |
| MySQL | 8.0 | 业务源库 + 报表结果库 |
| DataX | 3.x | MySQL ↔ HDFS 双向同步 |
| Maxwell | 1.29 | 监听 binlog 采集增量 |
| Kafka | 3.x | 采集缓冲 |
| Flume | 1.9 | 日志与增量数据落 HDFS |
| DolphinScheduler | 2.0.5 | 工作流调度 |
| FineBI | 6.0 | 可视化看板，直连 MySQL `gmall_report` |

---

## 三、仓库结构

```
gmall-warehouse/
├── README.md
├── scripts/                     # 各层 ETL 脚本（Shell + 内嵌 Hive SQL）
│   ├── 01_full/                 # 业务全量同步
│   │   └── mysql_to_hdfs_full.sh
│   ├── 02_inc/                  # 增量采集（业务 binlog + 埋点日志）
│   │   ├── mysql_to_kafka_inc_init.sh
│   │   ├── collect_log_to_kafka.sh
│   │   ├── hdfs_to_ods_db.sh
│   │   └── hdfs_to_ods_log.sh
│   ├── 03_dim/                  # 维度层
│   │   ├── ods_to_dim_init.sh   # 首次全量构建（含拉链表初始化）
│   │   └── ods_to_dim.sh        # 每日增量
│   ├── 04_dwd/                  # 明细层
│   │   ├── ods_to_dwd_init.sh   # 首次全量构建
│   │   └── ods_to_dwd.sh        # 每日增量
│   ├── 05_dws/                  # 汇总层
│   │   ├── dwd_to_dws_1d_init.sh
│   │   ├── dwd_to_dws_1d.sh
│   │   ├── dws_1d_to_dws_nd.sh
│   │   ├── dws_1d_to_dws_td_init.sh
│   │   └── dws_1d_to_dws_td.sh
│   ├── 06_ads/                  # 指标层
│   │   └── dws_to_ads.sh
│   └── 07_export/               # 结果导出
│       └── hdfs_to_mysql.sh
├── datax/
│   ├── import/                  # 17 个全量表导入配置
│   └── export/                  # 5 个 ADS 表导出配置
├── sql/                         # 建表语句（从 Hive Metastore 实际导出）
│   ├── 01_ods.sql
│   ├── 02_dim.sql
│   ├── 03_dwd.sql
│   ├── 04_dws.sql
│   ├── 05_ads.sql
│   ├── 06_mysql_report.sql
│   ├── 07_bi_dashboard.sql      # 看板各组件取数 SQL（口径说明）
│   └── 99_others.sql
├── docs/
│   └── dashboard-2022-06-09.png # FineBI 运营日报看板截图
└── verify/
    └── verify_gmall.sh          # 数据落地校验脚本
```

---

## 四、数仓分层与表数量

| 层 | 表数 | 说明 |
|---|---|---|
| ODS | 31 | 与源系统同构，只做字段映射和分区，不做清洗 |
| DIM | 8 | 维度层，含 5 张全量快照维度和 1 张拉链表 `dim_user_zip` |
| DWD | 10 | 明细层，按订单、用户、商品、支付等主题拆分 |
| DWS | 10 | 汇总层，按 1d / nd / td 三种粒度做轻度聚合 |
| ADS | 5 | 指标层，直接对接报表 |

**拉链表设计**：`dim_user_zip` 用 `start_date` / `end_date` 记录每条用户状态的有效区间，`end_date = 9999-12-31` 表示"至今有效"。首次构建时所有用户写入 `dt=9999-12-31` 分区作为基准，之后每天对比变更，旧记录封口、新状态开新链，每天产出一个全量快照分区。

**累积快照设计**：`dwd_trade_trade_flow_acc` 记录订单从下单到支付到完成的整个流转过程，未走完的订单 `end_date` 固定为 `9999-12-31`，每次运行命中已存在的订单就更新该行，而不是追加新行。

---

## 五、环境与部署

### 5.1 集群规划

3 台虚拟机，主机名 `n1` / `n2` / `n3`：

| 主机 | 内存 | 角色 |
|---|---|---|
| n1 | 3.8G | NameNode、ResourceManager、Hive Metastore/HS2、MySQL、Kafka、Flume、Maxwell、DolphinScheduler |
| n2 | 2G | DataNode、NodeManager |
| n3 | 1.8G | DataNode、NodeManager |

YARN 内存按节点分配，避免超卖导致容器被强杀：

```xml
<!-- n1 -->
yarn.nodemanager.resource.memory-mb = 2048
yarn.scheduler.maximum-allocation-mb = 2048
yarn.scheduler.minimum-allocation-mb = 512
yarn.nodemanager.vmem-check-enabled = false

<!-- n2 / n3 -->
yarn.nodemanager.resource.memory-mb = 1024
yarn.scheduler.maximum-allocation-mb = 1024
yarn.nodemanager.vmem-check-enabled = false
```

三个节点合计 4096MB，与物理内存匹配，不超卖。

### 5.2 建表

按顺序执行 `sql/` 下的脚本：

```bash
hive -f sql/01_ods.sql
hive -f sql/02_dim.sql
hive -f sql/03_dwd.sql
hive -f sql/04_dws.sql
hive -f sql/05_ads.sql

# 报表库在 MySQL 侧
mysql -uroot -p < sql/06_mysql_report.sql
```

> `sql/` 下的语句是从 Hive Metastore 用 `show create table` 实际导出的，与线上表结构完全一致。

### 5.3 采集通道启动

```bash
# 基础服务
zkServer.sh start           # n1
kafka-server-start.sh -daemon $KAFKA_HOME/config/server.properties
start-dfs.sh && start-yarn.sh
hive --service metastore &  # 或 hive --service hiveserver2 &

# 采集链路
mysql_to_kafka_inc_init.sh  # 启动 Maxwell
collect_log_to_kafka.sh     # 启动埋点日志生成与 Flume 采集
```

---

## 六、按天跑数流程

以下以 `2022-06-09` 为例，所有脚本都支持传入日期，不传默认为前一天。

### 第一步：业务全量同步

```bash
mysql_to_hdfs_full.sh all 2022-06-09
```

17 张全量表逐张用 DataX 导入，`writeMode=truncate`，重跑不会产生重复文件。

### 第二步：增量数据进 ODS

```bash
hdfs_to_ods_db.sh all 2022-06-09    # 业务增量（Maxwell→Kafka→Flume 已落到 HDFS）
hdfs_to_ods_log.sh 2022-06-09       # 埋点日志
```

用 `load data inpath ... into table ... partition(dt=...)` 装载，`inpath` 会把源文件**移动到** Hive 表目录，天然避免重复装载。

### 第三步：DIM 层

```bash
ods_to_dim.sh all 2022-06-09
```

生成 8 张维度表，其中 `dim_user_zip` 走拉链表逻辑。

### 第四步：DWD 层

```bash
ods_to_dwd.sh all 2022-06-09
```

10 张明细表，包含事务事实表、周期快照事实表、累积快照事实表三类。

### 第五步：DWS 层

```bash
dwd_to_dws_1d.sh all 2022-06-09    # 1 日粒度
dws_1d_to_dws_nd.sh all 2022-06-09 # N 日粒度（7/30 天）
dws_1d_to_dws_td.sh all 2022-06-09 # 历史至今
```

### 第六步：ADS 层与导出

```bash
dws_to_ads.sh all 2022-06-09       # 5 张指标表
hdfs_to_mysql.sh all 2022-06-09    # 导出到 MySQL gmall_report
```

**幂等设计**：整条链路上所有写操作都是"覆盖"语义——DataX 导入 `truncate`、ODS `load data inpath`（移动）、计算层 `insert overwrite ... partition(dt=...)`、导出 `writeMode=replace`。同一日期重跑任意次数，结果一致，不会翻倍。

---

## 七、调度

用 DolphinScheduler 2.0.5 编排，租户 `hadoop`，工作流 **gmall每日调度流程**：

- 10 个 Shell 节点**完全串行**，按业务依赖排序：全量同步 → 增量采集 → ODS 装载 → DIM → DWD → DWS(1d/nd/td) → ADS → 导出
- 用**全局参数 `dt`** 控制数据日期，改一处全流程生效
- 上线后每日定时触发，单次全链路运行约 **17 分钟**（实测 16 分 49 秒）
- 脚本统一放在 HDFS 资源中心 `/dolphinscheduler/hadoop/resources/scripts/`，节点通过资源引用调用，改脚本不用动工作流

---

## 八、数据验证

`verify/verify_gmall.sh` 做 6 项检查：

```bash
bash verify/verify_gmall.sh 2022-06-09
```

| # | 检查项 | 判定标准 |
|---|---|---|
| 1 | 调度任务状态 | 10 个任务全部成功 |
| 2 | ODS 分区完整性 | 31 张表在目标日期都有分区 |
| 3 | 全量同步一致性 | 17 张表 MySQL 源表行数 = ODS 行数，逐表比对 |
| 4 | 日志装载 | `ods_log_inc` 当日分区非空 |
| 5 | ADS 落库一致性 | 5 张表 Hive 行数 = MySQL `gmall_report` 行数 |
| 6 | 脏分区检查 | 无 `dt` 值带时间戳的异常分区 |

实测结果：6 项全部通过。

---

## 九、踩过的坑

**1. 调度任务报 `Permission denied`（exitCode=126）**

DolphinScheduler 从资源中心下载脚本后文件权限是 `644`，脚本里的 `$0` 递归调用自己时没有执行权限。试过 `hdfs dfs -chmod 755` 上传，但下载落地后仍是 644。最终把脚本内的 `$0` 改成 `bash $0`，绕开执行位问题。

**2. 动态分区产生带时间戳的脏分区**

`ods_to_dwd.sh` 里累积快照表的分区字段写了 `nvl(oi.finish_time, '9999-12-31')`，漏了 `date_format`，导致分区名变成 `dt=2022-06-09 12:34:35` 这种形式，Hive 把它们识别成独立分区。修正为：

```sql
nvl(date_format(nvl(oi.finish_time, log.finish_time), 'yyyy-MM-dd'), '9999-12-31')
```

同时要清理已经产生的脏分区：先 `alter table drop partition` 删元数据（外部表目录不会跟着删），再手动 `hdfs dfs -rm -r` 删掉孤儿目录。

**3. YARN 容器被强杀**

虚拟机内存小，NodeManager 默认按物理内存的 8G 配置，实际只有 2~4G，容器申请超限就被 kill。按节点真实内存下调 `resource.memory-mb` 并关掉虚拟内存检查后稳定。

---

## 十、数据规模说明

这是教学项目，数据量不大，如实说明：

- 单日 ODS 全量约 6565 行，日志 1361 条
- 订单表累计 1123 个订单，累积快照表 1123 行（一单一行，零重复）
- 跑的是 T+1 单日增量，不是海量数据压测

项目重点在**链路完整、口径统一、可重复运行**，不在数据量。

---

## 十一、可视化：FineBI 运营日报看板

在 5 张 ADS 指标表之上，用 FineBI 6.0 直连 MySQL `gmall_report`，搭了一屏运营日报看板，数据日期固定 `2022-06-09`、`recent_days = 1`。版式是顶部 4 个 KPI 横排，下面 4 张图。

![运营日报看板](docs/dashboard-2022-06-09.png)

| 组件 | 数据表 | 字段 | 当日值 |
|---|---|---|---|
| KPI 下单商品数 | `ads_order_stats_by_tm` | `SUM(order_count)` | 376 |
| KPI GMV | `ads_order_by_province` | `SUM(order_total_amount)` | 227.79 万 |
| KPI 支付成功人数 | `ads_user_action` | `payment_count` | 141 |
| KPI 订单数 | `ads_order_by_province` | `SUM(order_count)` | 185 |
| 省份下单分布 | `ads_order_by_province` | `province_name` / `order_total_amount` | 34 个省 |
| 各渠道访客数 | `ads_traffic_stats_by_channel` | `channel` / `uv_count` | 7 个渠道 |
| 品类下单数 | `ads_order_stats_by_cate` | `category3_name` / `order_count` | 6 类 |
| 品牌下单数 | `ads_order_stats_by_tm` | `tm_name` / `order_count` | 10 个品牌 |

各组件取数 SQL 见 [`sql/07_bi_dashboard.sql`](sql/07_bi_dashboard.sql)。

### 11.1 同一天的三个"订单数"不是一回事

看板一开始数字对不上，回查 DWS 建表语句才确认：

| 数字 | 口径 | DWS 里的写法 |
|---|---|---|
| 185 | 订单笔数 | `count(distinct order_id)`（`dws_trade_province_order_1d`） |
| 376 | 订单商品明细行数 | `count(*)`（`dws_trade_user_sku_order_1d`，一单多商品拆多行） |
| 155 | 下单人数 | 下单用户数（`dws_trade_user_order_1d`） |

三层粒度串起来就是：155 人 → 1.19 单/人 → 185 单 → 2.03 行/单 → 376 行。看板按口径分别标注，避免同一个"下单数"出现三个互相矛盾的值。

> 真件数应该用 `dws_trade_user_sku_order_1d.order_num_1d = sum(sku_num)`，但这列没有带到 ADS 层，所以 376 是**行数**不是**件数**。

### 11.2 `recent_days` 必须做明细过滤

ADS 表把 `recent_days = 1 / 7 / 30` 三份快照存在同一张表里。不加过滤直接求和，会同时算上 7 日和 30 日的累计值：`ads_order_by_province` 全表金额合计 **4208 万**，而单日实际只有 **227.79 万**，放大 18.47 倍。

FineBI 里有两个"过滤器"，区别在执行时机：

| 过滤器 | 生成的 SQL | 生效阶段 |
|---|---|---|
| 明细过滤 | `WHERE` | 聚合前 |
| 结果过滤器 | `HAVING` | 聚合后 |

`recent_days` 在 FineBI 里是数值字段，拖进**结果过滤器**会被当成指标，实际生成 `HAVING sum(recent_days) = 1`。同一品牌在最近 1 天和最近 7 天各有一行，`sum = 2`，条件不成立，整张图被筛空（地图还会退回世界地图）。所以 `dt` 和 `recent_days` 都用「明细过滤」→「等于」固定值，结果过滤器留空。

### 11.3 用户行为表不是漏斗

`ads_user_action` 一行 5 个指标：首页 139、详情页 200、加购 100、下单 155、支付 141。

- **首页 139 < 详情页 200**：详情页可以从活动页、搜索结果、分享链接直接进入，不必先经过首页。两个数是并列的"触达人数"，不是先后环节。
- **加购 100 < 下单 155**：存在「立即购买」路径绕过购物车。

所以这 5 个数只做并列柱状图，不画漏斗图——画成漏斗会得出"加购人数比下单人数少"这种自相矛盾的结论。

### 11.4 版式上踩的坑

- 画布比例要和导出一致：一开始用默认比例，导出 PDF 后内容只占页面 55%，右边大片空白。改成 16:9 附近、组件按三列对齐、KPI 拉通顶部一行后，才排满。
- 饼图的半径和角度都要绑指标：只绑了颜色（品牌名）、角度为空时，饼图会把 10 个扇区平均分配，看起来"每个品牌下单数一样"。
- 多系列柱状图会堆在一起：`ads_traffic_stats_by_channel` 把 `uv_count` 和 `sv_count` 都拖进纵轴就成了多系列，要么只留 `uv_count`，要么换成指标卡。
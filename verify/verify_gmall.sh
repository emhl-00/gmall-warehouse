#!/bin/bash
##############################################################
#  gmall 离线数仓 —— 数据落地验证脚本（只读，不写任何数据）
#  用法：bash verify_gmall.sh [日期]     默认 2022-06-09
#  例：  bash verify_gmall.sh 2022-06-09
##############################################################
APP=gmall
RPT=gmall_report
DT=${1:-2022-06-09}
MY="mysql -uroot -p00 -h127.0.0.1 -N"
PASS=0
FAIL=0

pass(){ PASS=$((PASS+1)); printf "  [通过] %s\n" "$1"; }
fail(){ FAIL=$((FAIL+1)); printf "  [异常] %s\n" "$1"; }

echo "=============================================================="
echo "  gmall 数仓数据落地验证      dt = $DT"
echo "=============================================================="

#--------------------------------------------------------------
echo
echo "【1】调度层：最近一次工作流的 10 个任务执行结果"
#--------------------------------------------------------------
$MY -e "select
  case state when 7 then '成功' when 6 then '失败' when 2 then '运行中' else concat('state=',state) end as 状态,
  name as 任务,
  concat(TIMESTAMPDIFF(SECOND,start_time,end_time),' 秒') as 耗时
from dolphinscheduler.t_ds_task_instance
where process_instance_id=(select max(id) from dolphinscheduler.t_ds_process_instance)
order by id;" 2>/dev/null | column -t
TOTAL=$($MY -e "select count(*) from dolphinscheduler.t_ds_task_instance where process_instance_id=(select max(id) from dolphinscheduler.t_ds_process_instance);" 2>/dev/null)
OKN=$($MY -e "select count(*) from dolphinscheduler.t_ds_task_instance where process_instance_id=(select max(id) from dolphinscheduler.t_ds_process_instance) and state=7;" 2>/dev/null)
[ "$OKN" = "$TOTAL" ] && [ "$TOTAL" -ge 10 ] && pass "10 个任务全部成功（$OKN/$TOTAL）" || fail "任务未全部成功（$OKN/$TOTAL）"

#--------------------------------------------------------------
echo
echo "【2】ODS 层：31 张表当天的分区是否都有文件"
#--------------------------------------------------------------
MISS=""
for t in $(hdfs dfs -ls /warehouse/$APP/ods 2>/dev/null | awk 'NR>1{print $NF}'); do
    d="$t/dt=$DT"
    if hdfs dfs -test -d "$d" 2>/dev/null; then
        n=$(hdfs dfs -ls "$d" 2>/dev/null | tail -n +2 | wc -l)
        [ "$n" -lt 1 ] && MISS="$MISS $(basename $t)(空目录)"
    else
        MISS="$MISS $(basename $t)(缺分区)"
    fi
done
[ -z "$MISS" ] && pass "ODS 31 张表 dt=$DT 分区全部有数据" || fail "缺失：$MISS"

#--------------------------------------------------------------
echo
echo "【3】全量表对账：MySQL 源表 vs ODS 全量表（应逐行相等）"
#--------------------------------------------------------------
FULL_TABS="activity_info activity_rule base_category1 base_category2 base_category3 base_dic base_province base_region base_trademark cart_info coupon_info promotion_pos promotion_refer sku_attr_value sku_info sku_sale_attr_value spu_info"

: > /tmp/_vg_mysql.txt
for t in $FULL_TABS; do
    c=$($MY -e "select count(*) from $APP.$t;" 2>/dev/null)
    echo "$t ${c:-ERR}" >> /tmp/_vg_mysql.txt
done

python3 - "$DT" $FULL_TABS << 'PYEOF' > /tmp/_vg_hive.sql
import sys
dt = sys.argv[1]
tabs = sys.argv[2:]
print(" union all ".join(
    "select '%s' as t, count(*) as c from %s.ods_%s_full where dt='%s'" % (x, "gmall", x, dt)
    for x in tabs) + ";")
PYEOF

hive -S -f /tmp/_vg_hive.sql 2>/dev/null | awk 'NF==2{print $1" "$2}' | sort > /tmp/_vg_hive.txt
sort /tmp/_vg_mysql.txt > /tmp/_vg_mysql_s.txt

echo "  源表(MySQL)                      ODS 表                       结果"
join /tmp/_vg_mysql_s.txt /tmp/_vg_hive.txt 2>/dev/null | \
while read name mc hc; do
    if [ "$mc" = "$hc" ]; then
        printf "  %-30s %-30s 一致(%s)\n" "$name" "ods_${name}_full" "$mc"
    else
        printf "  %-30s %-30s 【不一致 %s vs %s】\n" "$name" "ods_${name}_full" "$mc" "$hc"
    fi
done
DIFF=$(join /tmp/_vg_mysql_s.txt /tmp/_vg_hive.txt 2>/dev/null | awk '$2!=$3' | wc -l)
[ "$DIFF" = "0" ] && pass "17 张全量表：MySQL 源表行数 = ODS 行数" || fail "$DIFF 张全量表行数对不上"

#--------------------------------------------------------------
echo
echo "【4】日志表：ods_log_inc 当天的原始条数"
#--------------------------------------------------------------
LOGN=$(hdfs dfs -cat /warehouse/$APP/ods/ods_log_inc/dt=$DT/*.gz 2>/dev/null | gunzip 2>/dev/null | wc -l)
[ "$LOGN" -gt 0 ] && pass "日志落地 $LOGN 条" || fail "日志表为空"

#--------------------------------------------------------------
echo
echo "【5】ADS 层对账：Hive ADS 表 vs MySQL $RPT 库（应逐行相等）"
#--------------------------------------------------------------
ADS_TABS="ads_order_by_province ads_order_stats_by_cate ads_order_stats_by_tm ads_traffic_stats_by_channel ads_user_action"

: > /tmp/_vg_ads_my.txt
for t in $ADS_TABS; do
    c=$($MY -e "select count(*) from $RPT.$t;" 2>/dev/null)
    echo "$t ${c:-ERR}" >> /tmp/_vg_ads_my.txt
done

python3 - $ADS_TABS << 'PYEOF' > /tmp/_vg_ads.sql
import sys
tabs = sys.argv[1:]
print(" union all ".join(
    "select '%s' as t, count(*) as c from gmall.%s" % (x, x) for x in tabs) + ";")
PYEOF

hive -S -f /tmp/_vg_ads.sql 2>/dev/null | awk 'NF==2{print $1" "$2}' | sort > /tmp/_vg_ads_hive.txt
sort /tmp/_vg_ads_my.txt > /tmp/_vg_ads_my_s.txt

echo "  ADS 表                            MySQL                       结果"
join /tmp/_vg_ads_my_s.txt /tmp/_vg_ads_hive.txt 2>/dev/null | \
while read name mc hc; do
    if [ "$mc" = "$hc" ]; then
        printf "  %-32s %-28s 一致(%s)\n" "$name" "$mc 行" "$hc"
    else
        printf "  %-32s %-28s 【不一致 Hive=%s】\n" "$name" "$mc 行" "$hc"
    fi
done
ADIFF=$(join /tmp/_vg_ads_my_s.txt /tmp/_vg_ads_hive.txt 2>/dev/null | awk '$2!=$3' | wc -l)
[ "$ADIFF" = "0" ] && pass "ADS 5 张表：Hive 行数 = MySQL 行数" || fail "$ADIFF 张 ADS 表行数对不上"

#--------------------------------------------------------------
echo
echo "【6】结构检查：有没有被写成「带时间戳」的脏分区"
#--------------------------------------------------------------
PARTS=$(hdfs dfs -ls /warehouse/$APP/dwd/dwd_trade_trade_flow_acc 2>/dev/null | grep -o "dt=[^/]*$")
DIRTY=$(echo "$PARTS" | grep -c "dt=$DT ")
if [ "$DIRTY" -gt 0 ]; then
    fail "dwd_trade_trade_flow_acc 有 $DIRTY 个 dt=$DT 带时间戳的脏分区（动态分区少了 date_format）"
    echo "$PARTS" | grep "dt=$DT " | sed 's/^/         /'
    echo "         —— 后果：where dt='$DT' 读不到这张表当天的数据"
else
    pass "dwd_trade_trade_flow_acc 无脏分区"
fi

#--------------------------------------------------------------
echo
echo "=============================================================="
echo "  验证结果：通过 $PASS 项，异常 $FAIL 项"
echo "=============================================================="
[ "$FAIL" = "0" ] && exit 0 || exit 1
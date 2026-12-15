#!/bin/bash
DATAX_HOME=/home/hadoop/soft/datax

# 如果传入日期则do_date等于传入的日期，否则等于前一天日期
if [ -n "$2" ] ;then
    do_date=$2
else
    do_date=`date -d '-1 day' +%F`
fi

case $1 in
"activity_info")
    hdfs dfs -mkdir -p /origin_data/gmall/db/activity_info_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.activity_info.json -p"-Dtargetdir=/origin_data/gmall/db/activity_info_full/$do_date"
    ;;
"activity_rule")
    hdfs dfs -mkdir -p /origin_data/gmall/db/activity_rule_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.activity_rule.json -p"-Dtargetdir=/origin_data/gmall/db/activity_rule_full/$do_date"
    ;;
"base_trademark")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_trademark_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_trademark.json -p"-Dtargetdir=/origin_data/gmall/db/base_trademark_full/$do_date"
    ;;
"cart_info")
    hdfs dfs -mkdir -p /origin_data/gmall/db/cart_info_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.cart_info.json -p"-Dtargetdir=/origin_data/gmall/db/cart_info_full/$do_date"
    ;;
"base_category1")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_category1_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_category1.json -p"-Dtargetdir=/origin_data/gmall/db/base_category1_full/$do_date"
    ;;
"base_category2")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_category2_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_category2.json -p"-Dtargetdir=/origin_data/gmall/db/base_category2_full/$do_date"
    ;;
"base_category3")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_category3_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_category3.json -p"-Dtargetdir=/origin_data/gmall/db/base_category3_full/$do_date"
    ;;
"base_dic")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_dic_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_dic.json -p"-Dtargetdir=/origin_data/gmall/db/base_dic_full/$do_date"
    ;;
"base_province")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_province_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_province.json -p"-Dtargetdir=/origin_data/gmall/db/base_province_full/$do_date"
    ;;
"base_region")
    hdfs dfs -mkdir -p /origin_data/gmall/db/base_region_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.base_region.json -p"-Dtargetdir=/origin_data/gmall/db/base_region_full/$do_date"
    ;;
"coupon_info")
    hdfs dfs -mkdir -p /origin_data/gmall/db/coupon_info_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.coupon_info.json -p"-Dtargetdir=/origin_data/gmall/db/coupon_info_full/$do_date"
    ;;
"sku_info")
    hdfs dfs -mkdir -p /origin_data/gmall/db/sku_info_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.sku_info.json -p"-Dtargetdir=/origin_data/gmall/db/sku_info_full/$do_date"
    ;;
"spu_info")
    hdfs dfs -mkdir -p /origin_data/gmall/db/spu_info_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.spu_info.json -p"-Dtargetdir=/origin_data/gmall/db/spu_info_full/$do_date"
    ;;
"sku_attr_value")
    hdfs dfs -mkdir -p /origin_data/gmall/db/sku_attr_value_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.sku_attr_value.json -p"-Dtargetdir=/origin_data/gmall/db/sku_attr_value_full/$do_date"
    ;;
"sku_sale_attr_value")
    hdfs dfs -mkdir -p /origin_data/gmall/db/sku_sale_attr_value_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.sku_sale_attr_value.json -p"-Dtargetdir=/origin_data/gmall/db/sku_sale_attr_value_full/$do_date"
    ;;
"promotion_pos")
    hdfs dfs -mkdir -p /origin_data/gmall/db/promotion_pos_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.promotion_pos.json -p"-Dtargetdir=/origin_data/gmall/db/promotion_pos_full/$do_date"
    ;;
"promotion_refer")
    hdfs dfs -mkdir -p /origin_data/gmall/db/promotion_refer_full/$do_date
    $DATAX_HOME/bin/datax.py $DATAX_HOME/job/import/gmall.promotion_refer.json -p"-Dtargetdir=/origin_data/gmall/db/promotion_refer_full/$do_date"
    ;;
"all")
    # 递归调用自身，依次执行所有表
    bash $0 activity_info $do_date
    bash $0 activity_rule $do_date
    bash $0 base_trademark $do_date
    bash $0 cart_info $do_date
    bash $0 base_category1 $do_date
    bash $0 base_category2 $do_date
    bash $0 base_category3 $do_date
    bash $0 base_dic $do_date
    bash $0 base_province $do_date
    bash $0 base_region $do_date
    bash $0 coupon_info $do_date
    bash $0 sku_info $do_date
    bash $0 spu_info $do_date
    bash $0 sku_attr_value $do_date
    bash $0 sku_sale_attr_value $do_date
    bash $0 promotion_pos $do_date
    bash $0 promotion_refer $do_date
    ;;
*)
    echo "Usage: $0 {表名|all} [日期]"
    exit 1
    ;;
esac

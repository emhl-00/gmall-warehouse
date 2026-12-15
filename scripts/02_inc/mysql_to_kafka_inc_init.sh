#!/bin/bash

# 增量表首日全量同步脚本（基于 Maxwell bootstrap）
# 原理：maxwell-bootstrap 把指定表的历史全量数据以 bootstrap 方式发到 topic_db，
# 再由 f3 落地到 HDFS 的 表名_inc/日期，从而让增量表在首日也有完整数据。

MAXWELL_HOME=/home/hadoop/soft/maxwell

import_data() {
    $MAXWELL_HOME/bin/maxwell-bootstrap --database gmall --table $1 --config $MAXWELL_HOME/config.properties
}

case $1 in
"cart_info")
    import_data cart_info
;;
"comment_info")
    import_data comment_info
;;
"coupon_use")
    import_data coupon_use
;;
"favor_info")
    import_data favor_info
;;
"order_detail")
    import_data order_detail
;;
"order_detail_activity")
    import_data order_detail_activity
;;
"order_detail_coupon")
    import_data order_detail_coupon
;;
"order_info")
    import_data order_info
;;
"order_refund_info")
    import_data order_refund_info
;;
"order_status_log")
    import_data order_status_log
;;
"payment_info")
    import_data payment_info
;;
"refund_payment")
    import_data refund_payment
;;
"user_info")
    import_data user_info
;;
"all")
    import_data cart_info
    import_data comment_info
    import_data coupon_use
    import_data favor_info
    import_data order_detail
    import_data order_detail_activity
    import_data order_detail_coupon
    import_data order_info
    import_data order_refund_info
    import_data order_status_log
    import_data payment_info
    import_data refund_payment
    import_data user_info
;;
*)
    echo "Usage: $0 {表名|all}"
    exit 1
;;
esac

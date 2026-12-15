#!/bin/bash
#==============================================================================
# lg.sh  ——  gmall 电商数仓「模拟数据生成器」一键启动脚本（本机整合版）
#
# 它做什么：
#   启动 /home/hadoop/mock 下的 gmall-remake-mock 程序，按 application.yml
#   里的 mock.date 生成【某一天】的模拟数据，一次生成两类：
#     1) 埋点日志 -> /home/hadoop/soft/applog/log/app.log（由 Flume f1 采集）
#     2) 业务数据 -> MySQL gmall 库各业务表（由 Maxwell 采集）
#
# 用法（在 n1 上，任意目录均可，因为 /home/hadoop/bin 已加入 PATH）：
#   lg.sh                      用当前 application.yml 的 mock.date 生成
#   lg.sh 2022-06-09           先把 mock.date 改成 2022-06-09（自动备份）再生成
#   lg.sh start [日期]         同上（兼容 start 写法）
#   lg.sh status               查看当前日期 / 进程 / 最新日志尾部
#   lg.sh check                启动前自检：文件、配置、采集通道是否就绪
#   lg.sh log                  实时跟踪最新一次运行日志（Ctrl+C 只退出查看）
#   lg.sh help                 显示帮助
#
# 重要安全说明：
#   * 本脚本只修改 mock.date 这一行，绝不修改 mock.clear.busi /
#     mock.clear.user / mock.new.user。每日增量生成时这三个必须都是 0，
#     否则程序会清空/重建业务数据（脚本在非 0 时会要求二次确认）。
#   * 真正生成前，请先启动采集通道：zk、kafka、f1、f2、f3、maxwell
#     （可用 lg.sh check 检查，用对应 *.sh start 启动）。
#   * 本脚本不会自动启动任何采集服务，也不会删除/修改任何表。
#   * 注意：本脚本只负责“生成数据”。数据落到 HDFS 哪个日期分区，由 Flume f3
#     配置 kafka_to_hdfs_db.conf 里的 mock_date 决定；生成 06-09 前需把它改成
#     2022-06-09 并重启 f3（lg.sh 不自动改 f3，避免影响采集通道）。
#==============================================================================

#----------------------------- 配置区（本机路径） -----------------------------
MOCK_HOME=/home/hadoop/mock
JAR_NAME=gmall-remake-mock-2023-05-15-3.jar
JAR="$MOCK_HOME/$JAR_NAME"
YML="$MOCK_HOME/application.yml"
LOGBACK="$MOCK_HOME/logback.xml"
APP_LOG=/home/hadoop/soft/applog/log/app.log
JAVA_BIN=/usr/local/jdk/jdk1.8.0_491/bin/java
PID_FILE="$MOCK_HOME/.lg.pid"
#-------------------------------------------------------------------------------

# 纯文本前缀（不用颜色，保证 sh / bash 下显示一致）
info() { echo "[INFO] $*"; }
warn() { echo "[WARN] $*"; }
err()  { echo "[ERROR] $*" >&2; }
step() { echo "==> $*"; }

# 读取 yml 中 mock.date 的值（引号内的日期）
current_date() {
    grep -E '^[[:space:]]*mock\.date[[:space:]]*:' "$YML" 2>/dev/null \
        | head -n1 \
        | sed -E 's/.*"([0-9]{4}-[0-9]{2}-[0-9]{2})".*/\1/'
}

# 读取 yml 中某个数字开关的值，例如 read_num mock.clear.busi
read_num() {
    local key="$1"
    grep -E "^[[:space:]]*${key}[[:space:]]*:" "$YML" 2>/dev/null \
        | head -n1 \
        | sed -E 's/.*:[[:space:]]*([0-9]+).*/\1/'
}

# 查找正在运行的 mock 进程 PID
mock_pid() {
    ps -ef | grep -F "$JAR_NAME" | grep -v grep | awk '{print $2}' | head -n1
}

# 检查必备文件（致命缺失返回 1）
check_files() {
    if [ ! -x "$JAVA_BIN" ]; then
        err "找不到可执行 java：$JAVA_BIN（请确认 JDK 路径）"
        return 1
    fi
    if [ ! -f "$JAR" ]; then
        err "找不到模拟器 jar：$JAR"
        return 1
    fi
    if [ ! -f "$YML" ]; then
        err "找不到配置文件：$YML"
        return 1
    fi
    if [ ! -f "$LOGBACK" ]; then
        warn "找不到 logback：$LOGBACK（埋点日志可能无法写到 app.log）"
    fi
    return 0
}

# 检查采集通道进程（只检查、不启动）
check_channels() {
    local item name pat
    for item in \
        "ZooKeeper|QuorumPeerMain" \
        "Kafka|kafka.Kafka" \
        "Flume-f1(日志到Kafka)|file_to_kafka.conf" \
        "Flume-f2(日志到HDFS)|kafka_to_hdfs_log.conf" \
        "Flume-f3(业务到HDFS)|kafka_to_hdfs_db.conf" \
        "Maxwell(MySQL到Kafka)|com.zendesk.maxwell.Maxwell" ; do
        name="${item%%|*}"
        pat="${item#*|}"
        if ps -ef | grep -E "$pat" | grep -v grep >/dev/null 2>&1; then
            echo "  [  OK  ] $name"
        else
            echo "  [  --  ] $name 未运行"
        fi
    done
}

# 启动前自检
do_check() {
    step "文件与配置检查"
    check_files || true
    echo "  配置文件：$YML"
    echo "  当前 mock.date = $(current_date)"
    echo "  clear.busi=$(read_num mock.clear.busi)  clear.user=$(read_num mock.clear.user)  new.user=$(read_num mock.new.user)"
    echo "  埋点日志目标：$APP_LOG"
    if [ -f "$APP_LOG" ]; then
        echo "  app.log 已存在，当前大小：$(du -h "$APP_LOG" | awk '{print $1}')"
    else
        warn "app.log 尚不存在（首次生成时会自动创建）"
    fi
    echo
    step "采集通道进程检查（只检查，不会自动启动）"
    check_channels
    echo
    echo "提示：若有未运行项，可在 /home/hadoop 下用对应脚本启动，例如："
    echo "  sh zk.sh start ; sh kf.sh start ; sh f1.sh start ; sh f2.sh start ; sh f3.sh start ; sh mxw.sh start"
}

# 把 mock.date 改成目标日期（先备份）
set_date() {
    local target="$1" cur bak after
    cur="$(current_date)"
    if [ "$cur" = "$target" ]; then
        info "mock.date 已经是 $target，无需修改。"
        return 0
    fi
    bak="$YML.bak_lg"
    cp -f "$YML" "$bak" && info "已备份原配置到：$bak"
    sed -i -E "s#^([[:space:]]*mock\.date[[:space:]]*:[[:space:]]*).*#\1\"$target\"#" "$YML"
    after="$(current_date)"
    if [ "$after" = "$target" ]; then
        info "已修改 mock.date：$cur  ->  $after"
    else
        err "修改失败，当前 mock.date=$after，请手动检查 $YML"
        return 1
    fi
}

# 启动生成
do_start() {
    local date_arg="$1"
    check_files || exit 1

    local running
    running="$(mock_pid)"
    if [ -n "$running" ]; then
        err "已有模拟数据生成任务在运行（PID=$running），请勿重复启动。"
        echo "       查看进度：lg.sh log"
        exit 1
    fi

    # 日期参数校验与修改
    if [ -n "$date_arg" ]; then
        if ! echo "$date_arg" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
            err "日期格式错误：$date_arg（应为 YYYY-MM-DD，例如 2022-06-09）"
            exit 1
        fi
        set_date "$date_arg" || exit 1
    fi

    local use_date
    use_date="$(current_date)"
    if [ -z "$use_date" ]; then
        err "未能从 $YML 解析出 mock.date，请检查配置。"
        exit 1
    fi

    # 每日增量安全开关检查
    local cb cu nu ans
    cb="$(read_num mock.clear.busi)"
    cu="$(read_num mock.clear.user)"
    nu="$(read_num mock.new.user)"
    if [ "$cb" != "0" ] || [ "$cu" != "0" ] || [ "$nu" != "0" ]; then
        warn "当前增量开关不是全 0：clear.busi=$cb clear.user=$cu new.user=$nu"
        warn "每日增量生成必须保持 0，否则可能清空/重建业务数据！"
        printf '%s' "确认你是要做【首次历史数据生成】而非每日增量？输入 yes 继续，其它键取消："
        read -r ans
        if [ "$ans" != "yes" ]; then
            info "已取消，未做任何修改。"
            exit 0
        fi
    fi

    # 通道提醒（只提示，不阻断）
    echo
    step "采集通道状态（若未全部启动，数据可能生成了但采不到 HDFS）"
    check_channels
    echo

    local log_file="$MOCK_HOME/run_$use_date.log"
    step "开始生成业务日期 = $use_date 的模拟数据"
    info "运行日志：$log_file"
    info "后台启动中（一次性程序，跑完会自动退出，看到「演算完成」即结束）..."

    # 注意：这个 jar 的 main 方法里有一句「有参数就直接 return」，
    #   所以绝对不能传命令行参数（传了会秒退、退出码 0、日志全空）。
    # 日期与数据库地址由当前目录下的 application.yml 提供（第 35 行 mock.date）。
    cd "$MOCK_HOME" || exit 1
    nohup "$JAVA_BIN" -jar "$JAR" > "$log_file" 2>&1 &
    local pid=$!
    echo "$pid" > "$PID_FILE"

    sleep 20
    if ! kill -0 "$pid" 2>/dev/null; then
        err "进程已退出，启动失败。最后 40 行日志："
        tail -n 40 "$log_file"
        rm -f "$PID_FILE"
        exit 1
    fi
    if grep -q "APPLICATION FAILED TO START" "$log_file" 2>/dev/null; then
        err "检测到 Spring Boot 启动失败，最后 40 行日志："
        tail -n 40 "$log_file"
        rm -f "$PID_FILE"
        exit 1
    fi

    info "启动成功，PID=$pid"
    echo "------------------------------------------------------------"
    echo "  实时看进度：  lg.sh log"
    echo "  或直接：      tail -f $log_file"
    echo "  完成标志：    日志末尾出现「演算完成」，进程自动退出"
    echo "  查看状态：    lg.sh status"
    echo "  启动前自检：  lg.sh check"
    echo "------------------------------------------------------------"
    warn "若通道未启动，请先另开终端执行：sh zk.sh start ; sh kf.sh start ; sh f1.sh start ; sh f2.sh start ; sh f3.sh start ; sh mxw.sh start"
}

# 状态
do_status() {
    local pid latest
    pid="$(mock_pid)"
    echo "==================== lg.sh 状态 ===================="
    echo "配置文件：$YML"
    echo "当前 mock.date：$(current_date)"
    echo "clear.busi=$(read_num mock.clear.busi)  clear.user=$(read_num mock.clear.user)  new.user=$(read_num mock.new.user)"
    if [ -n "$pid" ]; then
        echo "模拟进程：运行中 PID=$pid"
    else
        echo "模拟进程：未运行（未启动或已结束）"
    fi
    latest="$(ls -t "$MOCK_HOME"/run_*.log 2>/dev/null | head -n1)"
    if [ -n "$latest" ]; then
        echo "最新运行日志：$latest"
        echo "---------------- 日志尾部 15 行 ----------------"
        tail -n 15 "$latest"
    else
        echo "暂无 run_*.log 运行日志"
    fi
    echo "===================================================="
}

# 跟踪日志
do_log() {
    local latest
    latest="$(ls -t "$MOCK_HOME"/run_*.log 2>/dev/null | head -n1)"
    if [ -z "$latest" ]; then
        err "没找到 $MOCK_HOME/run_*.log"
        exit 1
    fi
    info "跟踪 $latest （Ctrl+C 仅退出查看，不会停止生成）"
    tail -f "$latest"
}

usage() {
    cat <<'EOF'
lg.sh —— gmall 模拟数据生成器一键脚本

用法：
  lg.sh                      用当前 application.yml 的 mock.date 生成
  lg.sh 2022-06-09           先把 mock.date 改成 2022-06-09（自动备份）再生成
  lg.sh start [日期]         同上（兼容 start 写法）
  lg.sh check                启动前自检（文件/配置/采集通道）
  lg.sh status               查看当前日期、进程、最新日志尾部
  lg.sh log                  实时跟踪最新运行日志
  lg.sh help                 显示本帮助

说明：
  * 只改 mock.date，不动 clear.busi / clear.user / new.user（每日增量须为 0）。
  * 生成前请确保 zk、kafka、f1、f2、f3、maxwell 已启动（lg.sh check 可查）。
  * 生成的埋点日志进 app.log（f1 采集），业务数据进 MySQL gmall（Maxwell 采集）。
  * HDFS 分区日期由 f3 的 mock_date 决定，生成新一天前需同步改 f3 并重启。
EOF
}

#----------------------------- 参数入口 -----------------------------
case "${1:-}" in
    "" )
        do_start ""
        ;;
    start )
        do_start "${2:-}"
        ;;
    status )
        do_status
        ;;
    check )
        do_check
        ;;
    log )
        do_log
        ;;
    help|-h|--help )
        usage
        ;;
    * )
        # 其它参数一律视为日期
        do_start "$1"
        ;;
esac

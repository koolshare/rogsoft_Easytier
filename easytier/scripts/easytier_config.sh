#!/bin/sh
# shellcheck disable=SC3043,SC2154

# EasyTier core control script for KoolCenter / Asuswrt-Merlin Software Center
# Strictly POSIX / BusyBox ash compatible.

if [ -f /koolshare/scripts/base.sh ]; then
    . /koolshare/scripts/base.sh
fi
export PATH="${PATH:+${PATH}:}/koolshare/bin:/koolshare/scripts:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

if ! type echo_date >/dev/null 2>&1; then
    eval 'echo_date() { echo "【$(date +"%Y年%m月%d日 %H:%M:%S")】: $*"; }'
fi

if ! type http_response >/dev/null 2>&1; then
    eval 'http_response() { echo "$1"; }'
fi

CONFIG_FILE="/koolshare/configs/easytier.toml"
MACHINE_ID_FILE="/koolshare/configs/et_machine_id"
EASYTIER_BIN="/koolshare/bin/easytier-core"
PID_FILE="/var/run/easytier.pid"
START_TIME_FILE="/tmp/easytier_start_time"
FW_STATE_FILE="/tmp/easytier_fw_state"
LOCK_FILE="/var/lock/easytier.lock"
LOG_FILE="/tmp/upload/easytier_log.txt"
RUNTIME_LOG="/tmp/upload/easytier_runtime.log"
CONNINFO_CACHE_DIR="/tmp/easytier_conninfo"

# Parse KoolCenter httpdb contract:
#   httpdb passes: $1=<numeric_req_id> $2=<operation> [$3="web_submit"]
#   CLI / init.d / cru passes: $1=<operation>
case "$1" in
    ''|*[!0-9]*)
        OPERATION="$1"
        WEB_SUBMIT=""
        ;;
    *)
        OPERATION="$2"
        WEB_SUBMIT="$3"
        ;;
esac

# Export easytier_* variables from dbus so web_submit fields are visible directly.
eval "$(dbus export easytier_ 2>/dev/null)" || true

set_lock() {
    mkdir -p "$(dirname "${LOCK_FILE}")" 2>/dev/null || true
    exec 9>"${LOCK_FILE}"
    if type flock >/dev/null 2>&1; then
        flock -n 9 || {
            echo_date "⚠️ 检测到另一个 EasyTier 任务正在执行，请稍后再试" >> "${LOG_FILE}" 2>/dev/null
            [ "${WEB_SUBMIT}" = "web_submit" ] && http_response "busy"
            exit 1
        }
    fi
}

acquire_lock_wait() {
    local max_wait="${1:-30}" i=0
    mkdir -p "$(dirname "${LOCK_FILE}")" 2>/dev/null || true
    exec 9>"${LOCK_FILE}"
    if type flock >/dev/null 2>&1; then
        while ! flock -n 9 2>/dev/null; do
            i=$((i + 1))
            if [ "${i}" -ge "${max_wait}" ]; then
                exec 9>&- 2>/dev/null || true
                return 1
            fi
            sleep 1
        done
    fi
    return 0
}

unset_lock() {
    flock -u 9 2>/dev/null || true
    exec 9>&- 2>/dev/null || true
}

ensure_log_dir() {
    mkdir -p "$(dirname "${LOG_FILE}")" 2>/dev/null || true
}

# Fast status polling path — never writes LOG_FILE, never acquires lock.
check_status() {
    local pid=""
    if [ -f "${PID_FILE}" ]; then
        pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
        if [ -n "${pid}" ] && kill -0 "${pid}" 2>/dev/null; then
            http_response "运行"
        else
            http_response "异常"
        fi
    else
        http_response "停止"
    fi
}

is_running() {
    local pid=""
    [ -f "${PID_FILE}" ] || return 1
    pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
    [ -n "${pid}" ] && kill -0 "${pid}" 2>/dev/null
}

find_core_pids() {
    local p pid a0 a1
    for p in /proc/[0-9]*/cmdline; do
        [ -r "${p}" ] || continue
        pid="${p#/proc/}"
        pid="${pid%/cmdline}"
        [ "${pid}" = "$$" ] && continue
        a0=$(tr '\0' '\n' < "${p}" 2>/dev/null | sed -n '1p')
        if [ "${a0}" = "${EASYTIER_BIN}" ]; then
            echo "${pid}"
        else
            case "${a0}" in
                sh|*/sh|ash|*/ash|bash|*/bash)
                    a1=$(tr '\0' '\n' < "${p}" 2>/dev/null | sed -n '2p')
                    [ "${a1}" = "${EASYTIER_BIN}" ] && echo "${pid}"
                    ;;
            esac
        fi
    done
}

cleanup_stray_core_pids() {
    local keep_pid="${1:-}" spid="" i=1 remaining="" still=""
    for spid in $(find_core_pids); do
        [ -n "${keep_pid}" ] && [ "${spid}" = "${keep_pid}" ] && continue
        kill "${spid}" 2>/dev/null || true
        remaining="${remaining} ${spid}"
    done
    [ -z "${remaining}" ] && return 0
    echo_date "⚠️ 清理残留/重复 EasyTier 进程 (PID:${remaining})"
    while [ "${i}" -le 5 ]; do
        still=""
        for spid in ${remaining}; do
            if kill -0 "${spid}" 2>/dev/null; then
                still="${still} ${spid}"
            fi
        done
        [ -z "${still}" ] && return 0
        remaining="${still}"
        sleep 1
        i=$((i + 1))
    done
    for spid in ${remaining}; do
        kill -9 "${spid}" 2>/dev/null || true
    done
    sleep 1
    return 0
}

get_startup_mode() {
    local mode="${easytier_startup_mode}"
    case "${mode}" in
        cmd|config|web) echo "${mode}" ;;
        *)
            if [ -n "${easytier_config_content_encoded}" ] || [ -n "${easytier_config_content}" ] || { [ -s "${CONFIG_FILE}" ] && [ -z "${easytier_network_name}" ]; }; then
                echo "config"
            else
                echo "cmd"
            fi
            ;;
    esac
}

decode_base64() {
    if type base64 >/dev/null 2>&1; then
        printf '%s' "$1" | base64 -d 2>/dev/null
    elif type base64_decode >/dev/null 2>&1; then
        printf '%s' "$1" | base64_decode 2>/dev/null
    elif type openssl >/dev/null 2>&1; then
        printf '%s' "$1" | openssl base64 -d -A 2>/dev/null
    fi
}

ensure_machine_id() {
    local custom_uuid="${easytier_web_uuid}"
    mkdir -p "$(dirname "${MACHINE_ID_FILE}")" 2>/dev/null || true
    if [ -n "${custom_uuid}" ]; then
        printf '%s\n' "${custom_uuid}" | tr -d ' \r' > "${MACHINE_ID_FILE}"
        chmod 600 "${MACHINE_ID_FILE}" 2>/dev/null || true
    fi
    if [ ! -s "${MACHINE_ID_FILE}" ]; then
        if [ -r /proc/sys/kernel/random/uuid ]; then
            cat /proc/sys/kernel/random/uuid > "${MACHINE_ID_FILE}"
        else
            date +%s | awk '{ printf "00000000-0000-4000-8000-%012x\n", $1 }' > "${MACHINE_ID_FILE}"
        fi
        chmod 600 "${MACHINE_ID_FILE}" 2>/dev/null || true
    fi
    tr -d ' \r\n' < "${MACHINE_ID_FILE}" 2>/dev/null
}

validate_toml_file() {
    local cfg="$1"
    if [ ! -s "${cfg}" ]; then
        echo_date "❌ 配置文件不存在或为空: ${cfg}"
        return 1
    fi
    if [ -x "${EASYTIER_BIN}" ] && "${EASYTIER_BIN}" --help 2>&1 | grep -q -- "--check-config"; then
        local out rc
        out=$("${EASYTIER_BIN}" --check-config --config-file "${cfg}" 2>&1)
        rc=$?
        if [ "${rc}" -ne 0 ]; then
            echo_date "❌ 配置文件校验失败 (--check-config):"
            [ -n "${out}" ] && printf '%s\n' "${out}"
            return 1
        fi
        echo_date "✅ 配置文件语法校验通过 (--check-config)"
    fi
    return 0
}

save_config() {
    local mode decoded_content=""
    mode=$(get_startup_mode)
    mkdir -p "$(dirname "${CONFIG_FILE}")" 2>/dev/null || true

    # Sync core configuration keys back to dbus
    if type dbus >/dev/null 2>&1; then
        [ -n "${easytier_startup_mode}" ] && dbus set easytier_startup_mode="${easytier_startup_mode}" 2>/dev/null || true
        [ -n "${easytier_autostart}" ] && dbus set easytier_autostart="${easytier_autostart}" 2>/dev/null || true
        [ -n "${easytier_enable}" ] && dbus set easytier_enable="${easytier_enable}" 2>/dev/null || true
    fi

    if [ "${mode}" = "config" ]; then
        if [ -n "${easytier_config_content_encoded}" ]; then
            decoded_content=$(decode_base64 "${easytier_config_content_encoded}")
            if [ -z "${decoded_content}" ] && [ -n "${easytier_config_content}" ]; then
                decoded_content="${easytier_config_content}"
            fi
        elif [ -n "${easytier_config_content}" ]; then
            decoded_content="${easytier_config_content}"
        fi

        if [ -n "${decoded_content}" ]; then
            printf '%s\n' "${decoded_content}" | tr -d '\r' > "${CONFIG_FILE}"
            chmod 600 "${CONFIG_FILE}" 2>/dev/null || true
            if type dbus >/dev/null 2>&1; then
                [ -n "${easytier_config_content_encoded}" ] && dbus set easytier_config_content_encoded="${easytier_config_content_encoded}" 2>/dev/null || true
                dbus set easytier_config_content="" 2>/dev/null || true
            fi
            echo_date "✅ TOML 配置文件已保存到 ${CONFIG_FILE}"
            return 0
        elif [ -s "${CONFIG_FILE}" ]; then
            echo_date "ℹ️ 请求未携带新的配置内容，保留现有配置文件 ${CONFIG_FILE}"
            return 0
        else
            echo_date "❌ 配置文件内容不能为空"
            return 1
        fi
    elif [ "${mode}" = "web" ]; then
        ensure_machine_id >/dev/null
        if [ -z "${easytier_web_config}" ] && [ "${OPERATION}" = "save_config" ]; then
            echo_date "❌ Web 控制台服务器地址不能为空"
            return 1
        fi
        echo_date "✅ Web 控制台配置已保存"
        return 0
    else
        # cmd mode
        if [ -z "${easytier_network_name}" ] && [ "${OPERATION}" = "save_config" ]; then
            echo_date "⚠️ 网络名称为空，请确认是否已填写完整组网参数"
        fi
        echo_date "✅ 命令行模式配置已保存"
        return 0
    fi
}

save_autostart_config() {
    local val="${easytier_autostart:-0}"
    case "${val}" in
        1|true|on) val="1" ;;
        *) val="0" ;;
    esac
    if type dbus >/dev/null 2>&1; then
        dbus set easytier_autostart="${val}" 2>/dev/null || return 1
        echo_date "✅ 自启动配置已保存 (easytier_autostart=${val})"
        return 0
    fi
    echo_date "❌ dbus 命令不可用"
    return 1
}

# Parse newline/comma-separated list into positional args appended to "$@"
# Usage: append_list_args FLAG RAW_VALUE
# Caller sets LIST_ARGS? No — POSIX sh has no nameref; we write tokens into a temp newline stream
# or append directly via a global helper file / eval-free loop. Let's use newline-safe file!
# Wait: we can accumulate args in a small function using `set --` ONLY inside the spawner!
emit_list_items() {
    local raw="$1"
    [ -n "${raw}" ] || return 0
    printf '%s\n' "${raw}" | tr ',\r' '\n\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep -v '^$'
}

detect_no_tun() {
    local mode="$1"
    if [ "${mode}" = "config" ]; then
        grep -Eq '^[[:space:]]*no_tun[[:space:]]*=[[:space:]]*true' "${CONFIG_FILE}" 2>/dev/null
        return $?
    elif [ "${mode}" = "cmd" ]; then
        [ "${easytier_no_tun}" = "1" ]
        return $?
    fi
    return 1
}

ensure_tun_device() {
    if [ ! -e /dev/net/tun ]; then
        if ! grep -qs '^tun ' /proc/modules 2>/dev/null; then
            modprobe tun 2>/dev/null || true
        fi
    fi
    if [ ! -e /dev/net/tun ]; then
        local krel
        krel=$(uname -r 2>/dev/null)
        [ -f "/lib/modules/${krel}/kernel/drivers/net/tun.ko" ] && insmod "/lib/modules/${krel}/kernel/drivers/net/tun.ko" 2>/dev/null || true
    fi
    if [ ! -e /dev/net/tun ]; then
        mkdir -p /dev/net 2>/dev/null || true
        mknod /dev/net/tun c 10 200 2>/dev/null || true
        chmod 600 /dev/net/tun 2>/dev/null || true
    fi
    if [ -e /dev/net/tun ]; then
        return 0
    fi
    return 1
}

get_effective_tunname() {
    local mode="$1"
    local name=""
    if [ "${mode}" = "config" ] && [ -s "${CONFIG_FILE}" ]; then
        name=$(grep -E '^[[:space:]]*dev_name[[:space:]]*=' "${CONFIG_FILE}" 2>/dev/null | head -n 1 | awk -F'=' '{print $2}' | tr -d " '\"\\r")
    else
        name=$(printf '%s' "${easytier_tunname}" | tr -d ' \r\n')
    fi
    [ -z "${name}" ] && name="tun+"
    echo "${name}"
}

get_toml_ports_by_proto() {
    local proto="$1"
    [ -s "${CONFIG_FILE}" ] || return 0
    grep -oE "\"${proto}://(\[::\]|0\.0\.0\.0):[0-9]+\"" "${CONFIG_FILE}" 2>/dev/null | sed 's/.*:\([0-9][0-9]*\)"/\1/' | sort -u
}

ipt_add() {
    local table="$1"
    local chain="$2"
    shift 2
    if [ "${table}" = "nat" ]; then
        iptables -t nat -C "${chain}" "$@" 2>/dev/null || iptables -t nat -A "${chain}" "$@" 2>/dev/null
        if [ $? -eq 0 ]; then
            printf 'nat|%s|%s\n' "${chain}" "$*" >> "${FW_STATE_FILE}"
        fi
    else
        iptables -C "${chain}" "$@" 2>/dev/null || iptables -I "${chain}" "$@" 2>/dev/null
        if [ $? -eq 0 ]; then
            printf 'filter|%s|%s\n' "${chain}" "$*" >> "${FW_STATE_FILE}"
        fi
    fi
}

ipt_del_rule() {
    local table="$1"
    local chain="$2"
    shift 2
    if [ "${table}" = "nat" ]; then
        while iptables -t nat -D "${chain}" "$@" 2>/dev/null; do :; done
    else
        while iptables -D "${chain}" "$@" 2>/dev/null; do :; done
    fi
}

clear_firewall() {
    local table chain rule
    if [ -f "${FW_STATE_FILE}" ]; then
        while IFS='|' read -r table chain rule; do
            [ -n "${table}" ] && [ -n "${chain}" ] && [ -n "${rule}" ] || continue
            # shellcheck disable=SC2086
            ipt_del_rule "${table}" "${chain}" ${rule}
        done < "${FW_STATE_FILE}"
        rm -f "${FW_STATE_FILE}" 2>/dev/null || true
    fi
    # Fallback cleanup for default tun+ rules
    ipt_del_rule filter INPUT -i tun+ -j ACCEPT
    ipt_del_rule filter FORWARD -i tun+ -o br0 -j ACCEPT
    ipt_del_rule filter FORWARD -i br0 -o tun+ -j ACCEPT
    ipt_del_rule filter FORWARD -i tun+ -j ACCEPT
    ipt_del_rule nat POSTROUTING -o tun+ -j MASQUERADE
}

apply_firewall() {
    clear_firewall
    [ "${easytier_auto_firewall:-1}" = "1" ] || {
        echo_date "ℹ️ 自动防火墙配置已关闭，跳过规则添加"
        return 0
    }
    type iptables >/dev/null 2>&1 || return 0

    local mode tun_if p
    mode=$(get_startup_mode)
    tun_if=$(get_effective_tunname "${mode}")
    : > "${FW_STATE_FILE}" 2>/dev/null || true

    sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || true

    if ! detect_no_tun "${mode}"; then
        [ "${easytier_fw_tun_input:-1}" = "1" ] && ipt_add filter INPUT -i "${tun_if}" -j ACCEPT
        [ "${easytier_fw_et_to_lan:-1}" = "1" ] && ipt_add filter FORWARD -i "${tun_if}" -o br0 -j ACCEPT
        [ "${easytier_fw_lan_to_et:-1}" = "1" ] && ipt_add filter FORWARD -i br0 -o "${tun_if}" -j ACCEPT
        [ "${easytier_fw_et_to_wan:-0}" = "1" ] && ipt_add filter FORWARD -i "${tun_if}" -j ACCEPT
        [ "${easytier_fw_masq:-1}" = "1" ] && ipt_add nat POSTROUTING -o "${tun_if}" -j MASQUERADE
    fi

    if [ "${easytier_fw_wan_ports:-1}" = "1" ]; then
        if [ "${mode}" = "config" ]; then
            for p in $(get_toml_ports_by_proto tcp); do
                ipt_add filter INPUT -p tcp --dport "${p}" -j ACCEPT
            done
            for p in $(get_toml_ports_by_proto udp); do
                ipt_add filter INPUT -p udp --dport "${p}" -j ACCEPT
            done
            for p in $(get_toml_ports_by_proto ws); do
                ipt_add filter INPUT -p tcp --dport "${p}" -j ACCEPT
            done
            for p in $(get_toml_ports_by_proto wss); do
                ipt_add filter INPUT -p tcp --dport "${p}" -j ACCEPT
            done
            for p in $(get_toml_ports_by_proto wg); do
                ipt_add filter INPUT -p udp --dport "${p}" -j ACCEPT
            done
            for p in $(get_toml_ports_by_proto quic); do
                ipt_add filter INPUT -p udp --dport "${p}" -j ACCEPT
            done
        elif [ "${easytier_listener_mode:-ON}" = "ON" ] || [ "${mode}" = "web" ]; then
            if [ -n "${easytier_tcp_port}" ]; then
                ipt_add filter INPUT -p tcp --dport "${easytier_tcp_port}" -j ACCEPT
                ipt_add filter INPUT -p udp --dport "${easytier_tcp_port}" -j ACCEPT
            fi
            [ -n "${easytier_ws_port}" ] && ipt_add filter INPUT -p tcp --dport "${easytier_ws_port}" -j ACCEPT
            [ -n "${easytier_wss_port}" ] && ipt_add filter INPUT -p tcp --dport "${easytier_wss_port}" -j ACCEPT
            [ -n "${easytier_wg_port}" ] && ipt_add filter INPUT -p udp --dport "${easytier_wg_port}" -j ACCEPT
            if [ -n "${easytier_quic_port}" ]; then
                ipt_add filter INPUT -p tcp --dport "${easytier_quic_port}" -j ACCEPT
                ipt_add filter INPUT -p udp --dport "${easytier_quic_port}" -j ACCEPT
            fi
        fi
    fi

    echo_date "✅ 防火墙转发与端口放行规则已应用 (接口: ${tun_if})"
}

setup_cron() {
    type cru >/dev/null 2>&1 || return 0
    cru d easytier_logrotate >/dev/null 2>&1 || true
    cru d easytier_watch >/dev/null 2>&1 || true

    cru a easytier_logrotate "*/5 * * * * /koolshare/scripts/easytier_config.sh maintain" >/dev/null 2>&1 || true

    if [ "${easytier_check_enable}" = "1" ] && [ -n "${easytier_check_ips}" ]; then
        local interval="${easytier_check_interval:-2}"
        case "${interval}" in
            ''|*[!0-9]*) interval=2 ;;
        esac
        [ "${interval}" -lt 1 ] && interval=1
        [ "${interval}" -gt 59 ] && interval=59
        cru a easytier_watch "*/${interval} * * * * /koolshare/scripts/easytier_config.sh watchdog" >/dev/null 2>&1 || true
        echo_date "✅ 已注册连通性看门狗定时任务 (每 ${interval} 分钟检测)"
    fi
}

clear_cron() {
    type cru >/dev/null 2>&1 || return 0
    cru d easytier_logrotate >/dev/null 2>&1 || true
    cru d easytier_watch >/dev/null 2>&1 || true
    cru d easytier_check >/dev/null 2>&1 || true
}

rotate_runtime_log() {
    [ -f "${RUNTIME_LOG}" ] || return 0
    local size_kb
    size_kb=$(du -k "${RUNTIME_LOG}" 2>/dev/null | awk '{print $1}')
    case "${size_kb}" in
        ''|*[!0-9]*) return 0 ;;
    esac
    if [ "${size_kb}" -gt 1024 ]; then
        # Copy-truncate in place to preserve the inode held by easytier-core (O_APPEND).
        tail -n 300 "${RUNTIME_LOG}" > "${RUNTIME_LOG}.tmp" 2>/dev/null || true
        if [ -s "${RUNTIME_LOG}.tmp" ]; then
            cat "${RUNTIME_LOG}.tmp" > "${RUNTIME_LOG}" 2>/dev/null || : > "${RUNTIME_LOG}"
        else
            : > "${RUNTIME_LOG}"
        fi
        rm -f "${RUNTIME_LOG}.tmp" 2>/dev/null || true
    fi
}

guard_process() {
    [ "${easytier_enable}" = "1" ] || return 0

    mkdir -p "$(dirname "${LOCK_FILE}")" 2>/dev/null || true
    exec 9>"${LOCK_FILE}"
    if type flock >/dev/null 2>&1; then
        flock -n 9 || {
            exec 9>&- 2>/dev/null || true
            return 0
        }
    fi

    eval "$(dbus export easytier_ 2>/dev/null)" || true
    if [ "${easytier_enable}" = "1" ]; then
        if is_running; then
            local keep_pid
            keep_pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
            cleanup_stray_core_pids "${keep_pid}" >> "${RUNTIME_LOG}" 2>&1 || true
        else
            ensure_log_dir
            echo_date "⚠️ 检测到 EasyTier 进程异常退出，正在自动拉起..." >> "${RUNTIME_LOG}"
            run_logged start_easytier >/dev/null 2>&1 || true
        fi
    fi
    unset_lock
}

run_watchdog() {
    if [ "${easytier_enable}" != "1" ]; then
        return 0
    fi
    if [ -z "${easytier_check_ips}" ]; then
        return 0
    fi
    # Check basic internet reachability first to avoid restart loops offline
    if ! ping -c 2 -W 4 223.5.5.5 >/dev/null 2>&1; then
        echo_date "⚠️ 看门狗：外网未连通，跳过本轮虚拟网检测" >> "${RUNTIME_LOG}"
        return 0
    fi
    local ip any_ok=0
    for ip in $(emit_list_items "${easytier_check_ips}"); do
        if ping -c 2 -W 3 "${ip}" >/dev/null 2>&1; then
            any_ok=1
            break
        fi
    done
    if [ "${any_ok}" -eq 0 ]; then
        acquire_lock_wait 1 || return 0
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        if [ "${easytier_enable}" = "1" ]; then
            echo_date "❌ 看门狗：所有目标 IP (${easytier_check_ips}) 均无法连通，正在重启 EasyTier..." >> "${RUNTIME_LOG}"
            stop_easytier >/dev/null 2>&1 || true
            start_easytier >/dev/null 2>&1 || true
        fi
        unset_lock
    fi
}

spawn_easytier() {
    local vpn_key="${easytier_vpn_portal_private_key}"
    ensure_log_dir
    rotate_runtime_log
    (
        if [ -n "${vpn_key}" ]; then
            export ET_VPN_PORTAL_PRIVATE_KEY="${vpn_key}"
        fi
        cd /tmp || exit 1
        trap '' HUP
        if type nohup >/dev/null 2>&1; then
            exec nohup "${EASYTIER_BIN}" "$@" >> "${RUNTIME_LOG}" 2>&1 </dev/null 9>&-
        else
            exec "${EASYTIER_BIN}" "$@" >> "${RUNTIME_LOG}" 2>&1 </dev/null 9>&-
        fi
    ) &
    echo "$!" > "${PID_FILE}"
}

start_easytier() {
    local mode log_level item et_uuid vpn_portal
    echo_date "🚀 正在启动 EasyTier..."

    if is_running; then
        local cur_pid
        cur_pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
        cleanup_stray_core_pids "${cur_pid}"
        echo_date "✅ EasyTier 已在运行 (PID: ${cur_pid})"
        return 0
    fi
    rm -f "${PID_FILE}" 2>/dev/null || true
    cleanup_stray_core_pids

    if [ ! -f "${EASYTIER_BIN}" ]; then
        echo_date "❌ EasyTier 二进制文件不存在: ${EASYTIER_BIN}"
        return 1
    fi
    [ -x "${EASYTIER_BIN}" ] || chmod 755 "${EASYTIER_BIN}" 2>/dev/null || true

    mode=$(get_startup_mode)
    log_level="${easytier_log_level:-warn}"

    if ! detect_no_tun "${mode}"; then
        if ! ensure_tun_device; then
            echo_date "⚠️ 警告：无法自动创建 /dev/net/tun；如核心报错退出，请在高级设置开启 --no-tun"
        fi
    fi

    # Build positional args via "$@" without eval
    set --

    case "${mode}" in
        config)
            if ! validate_toml_file "${CONFIG_FILE}"; then
                return 1
            fi
            set -- -c "${CONFIG_FILE}"
            if [ -n "${log_level}" ] && [ "${log_level}" != "off" ]; then
                set -- "$@" --console-log-level "${log_level}"
            fi
            echo_date "使用配置文件模式启动: ${CONFIG_FILE}"
            ;;
        web)
            if [ -z "${easytier_web_config}" ]; then
                echo_date "❌ Web 控制台服务器地址不能为空"
                return 1
            fi
            case "${easytier_web_config}" in
                *://*) ;;
                *)
                    echo_date "⚠️ 提示：EasyTier 2.7+ 要求 -w 填写完整 URL（如 udp://config-server.easytier.cn:22020/用户名）"
                    ;;
            esac
            et_uuid=$(ensure_machine_id)
            set -- -w "${easytier_web_config}"
            [ -n "${et_uuid}" ] && set -- "$@" --machine-id "${et_uuid}"
            [ -n "${easytier_hostname}" ] && set -- "$@" --hostname "${easytier_hostname}"
            [ -n "${easytier_tunname}" ] && set -- "$@" --dev-name "${easytier_tunname}"
            if [ -n "${log_level}" ] && [ "${log_level}" != "off" ]; then
                set -- "$@" --console-log-level "${log_level}"
            fi
            echo_date "使用 Web 控制台模式启动: ${easytier_web_config}"
            ;;
        cmd|*)
            if [ -z "${easytier_network_name}" ]; then
                echo_date "❌ 启动失败：命令行模式下网络名称不能为空"
                return 1
            fi
            set -- --network-name "${easytier_network_name}"
            [ -n "${easytier_network_secret}" ] && set -- "$@" --network-secret "${easytier_network_secret}"
            [ "${easytier_ip_dhcp}" = "1" ] && set -- "$@" -d
            [ -n "${easytier_ipv4}" ] && set -- "$@" -i "${easytier_ipv4}"
            [ -n "${easytier_ipv6}" ] && set -- "$@" --ipv6 "${easytier_ipv6}"
            [ -n "${easytier_hostname}" ] && set -- "$@" --hostname "${easytier_hostname}"
            [ -n "${easytier_instance_name}" ] && set -- "$@" -m "${easytier_instance_name}"

            for item in $(emit_list_items "${easytier_peers}"); do
                set -- "$@" -p "${item}"
            done
            for item in $(emit_list_items "${easytier_proxy_networks}"); do
                set -- "$@" -n "${item}"
            done
            for item in $(emit_list_items "${easytier_exit_nodes}"); do
                set -- "$@" --exit-nodes "${item}"
            done
            for item in $(emit_list_items "${easytier_manual_routes}"); do
                set -- "$@" --manual-routes "${item}"
            done
            for item in $(emit_list_items "${easytier_mapped_listeners}"); do
                set -- "$@" --mapped-listeners "${item}"
            done
            for item in $(emit_list_items "${easytier_port_forward}"); do
                set -- "$@" --port-forward "${item}"
            done

            if [ "${easytier_listener_mode:-ON}" = "OFF" ]; then
                set -- "$@" --no-listener
            else
                if [ -n "${easytier_tcp_port}" ]; then
                    set -- "$@" -l "tcp:${easytier_tcp_port}" -l "udp:${easytier_tcp_port}"
                fi
                [ -n "${easytier_ws_port}" ] && set -- "$@" -l "ws:${easytier_ws_port}"
                [ -n "${easytier_wss_port}" ] && set -- "$@" -l "wss:${easytier_wss_port}"
                [ -n "${easytier_wg_port}" ] && set -- "$@" -l "wg:${easytier_wg_port}"
                [ -n "${easytier_quic_port}" ] && set -- "$@" -l "quic:${easytier_quic_port}"
            fi

            set -- "$@" -r "${easytier_rpc_portal:-15888}"
            [ -n "${easytier_rpc_portal_whitelist}" ] && set -- "$@" --rpc-portal-whitelist "${easytier_rpc_portal_whitelist}"
            [ -n "${easytier_tunname}" ] && set -- "$@" --dev-name "${easytier_tunname}"
            [ -n "${easytier_mtu}" ] && set -- "$@" --mtu "${easytier_mtu}"
            [ -n "${easytier_default_protocol}" ] && [ "${easytier_default_protocol}" != "-" ] && set -- "$@" --default-protocol "${easytier_default_protocol}"
            [ "${easytier_disable_encryption}" = "1" ] && set -- "$@" -u
            [ -n "${easytier_encryption_algorithm}" ] && [ "${easytier_encryption_algorithm}" != "aes-gcm" ] && set -- "$@" --encryption-algorithm "${easytier_encryption_algorithm}"
            [ -n "${easytier_compression}" ] && [ "${easytier_compression}" != "none" ] && set -- "$@" --compression "${easytier_compression}"

            if [ "${easytier_multi_thread}" = "1" ]; then
                set -- "$@" --multi-thread true
                [ -n "${easytier_multi_thread_count}" ] && set -- "$@" --multi-thread-count "${easytier_multi_thread_count}"
            elif [ "${easytier_multi_thread}" = "0" ]; then
                set -- "$@" --multi-thread false
            fi

            [ "${easytier_no_tun}" = "1" ] && set -- "$@" --no-tun
            [ "${easytier_smoltcp}" = "1" ] && set -- "$@" --use-smoltcp
            [ "${easytier_proxy_forward}" = "1" ] && set -- "$@" --proxy-forward-by-system
            [ "${easytier_disable_ipv6}" = "1" ] && set -- "$@" --disable-ipv6
            [ "${easytier_latency_first}" = "1" ] && set -- "$@" --latency-first
            [ "${easytier_exit_node}" = "1" ] && set -- "$@" --enable-exit-node
            [ -n "${easytier_socks_port}" ] && set -- "$@" --socks5 "${easytier_socks_port}"
            [ "${easytier_disable_p2p}" = "1" ] && set -- "$@" --disable-p2p
            [ "${easytier_p2p_only}" = "1" ] && set -- "$@" --p2p-only
            [ "${easytier_lazy_p2p}" = "1" ] && set -- "$@" --lazy-p2p
            [ "${easytier_need_p2p}" = "1" ] && set -- "$@" --need-p2p
            [ "${easytier_disable_udp}" = "1" ] && set -- "$@" --disable-udp-hole-punching
            [ "${easytier_disable_tcp}" = "1" ] && set -- "$@" --disable-tcp-hole-punching
            [ "${easytier_disable_sym}" = "1" ] && set -- "$@" --disable-sym-hole-punching
            [ -n "${easytier_udp_white_port}" ] && set -- "$@" --udp-whitelist "${easytier_udp_white_port}"
            [ -n "${easytier_tcp_white_port}" ] && set -- "$@" --tcp-whitelist "${easytier_tcp_white_port}"
            [ "${easytier_kcp_proxy}" = "1" ] && set -- "$@" --enable-kcp-proxy
            [ "${easytier_kcp_input}" = "1" ] && set -- "$@" --disable-kcp-input
            [ "${easytier_quic_proxy}" = "1" ] && set -- "$@" --enable-quic-proxy
            [ "${easytier_quic_input}" = "1" ] && set -- "$@" --disable-quic-input
            [ "${easytier_disable_relay_kcp}" = "1" ] && set -- "$@" --disable-relay-kcp true
            [ "${easytier_relay_kcp}" = "1" ] && set -- "$@" --enable-relay-foreign-network-kcp true
            [ "${easytier_disable_relay_quic}" = "1" ] && set -- "$@" --disable-relay-quic true
            [ "${easytier_relay_quic}" = "1" ] && set -- "$@" --enable-relay-foreign-network-quic true
            [ "${easytier_bind_device}" = "1" ] && set -- "$@" --bind-device true
            [ "${easytier_private_mode}" = "1" ] && set -- "$@" --private-mode true
            [ "${easytier_relay_all}" = "1" ] && set -- "$@" --relay-all-peer-rpc
            [ "${easytier_accept_dns}" = "1" ] && set -- "$@" --accept-dns true
            [ -n "${easytier_tld_dns_zone}" ] && [ "${easytier_accept_dns}" = "1" ] && set -- "$@" --tld-dns-zone "${easytier_tld_dns_zone}"
            [ "${easytier_disable_upnp}" = "1" ] && set -- "$@" --disable-upnp
            [ -n "${easytier_foreign_relay_bps_limit}" ] && set -- "$@" --foreign-relay-bps-limit "${easytier_foreign_relay_bps_limit}"
            [ -n "${easytier_instance_recv_bps_limit}" ] && set -- "$@" --instance-recv-bps-limit "${easytier_instance_recv_bps_limit}"

            if [ "${easytier_relay_network}" = "1" ]; then
                if [ -n "${easytier_whitelist}" ]; then
                    for item in $(emit_list_items "${easytier_whitelist}"); do
                        set -- "$@" --relay-network-whitelist "${item}"
                    done
                else
                    set -- "$@" --relay-network-whitelist
                fi
            fi

            for item in $(emit_list_items "${easytier_stun_servers}"); do
                set -- "$@" --stun-servers "${item}"
            done
            for item in $(emit_list_items "${easytier_tcp_stun_servers}"); do
                set -- "$@" --tcp-stun-servers "${item}"
            done

            vpn_portal="${easytier_vpn_portal}"
            if [ -n "${vpn_portal}" ]; then
                if [ -z "${easytier_vpn_portal_private_key}" ]; then
                    echo_date "⚠️ 已配置 VPN 门户但未填写门户私钥，跳过 --vpn-portal 参数"
                else
                    set -- "$@" --vpn-portal "${vpn_portal}"
                fi
            fi
            for item in $(emit_list_items "${easytier_vpn_portal_clients}"); do
                set -- "$@" --vpn-portal-client "${item}"
            done

            if [ -n "${easytier_extra_args}" ]; then
                for item in ${easytier_extra_args}; do
                    [ -n "${item}" ] && set -- "$@" "${item}"
                done
            fi

            if [ -n "${log_level}" ] && [ "${log_level}" != "off" ]; then
                set -- "$@" --console-log-level "${log_level}"
            fi
            echo_date "使用命令行模式启动 (网络: ${easytier_network_name})"
            ;;
    esac

    spawn_easytier "$@"
    sleep 2

    if is_running; then
        if [ -r /proc/uptime ]; then
            printf 'up:%s\n' "$(cut -d. -f1 /proc/uptime 2>/dev/null)" > "${START_TIME_FILE}" 2>/dev/null || true
        else
            date +%s > "${START_TIME_FILE}" 2>/dev/null || true
        fi
        dbus set easytier_enable="1" 2>/dev/null || true
        apply_firewall
        setup_cron
        echo_date "✅ EasyTier 启动成功 (PID: $(cat "${PID_FILE}" 2>/dev/null))"
        return 0
    else
        echo_date "❌ EasyTier 启动失败，进程已退出；最近运行日志："
        [ -s "${RUNTIME_LOG}" ] && tail -n 20 "${RUNTIME_LOG}"
        rm -f "${PID_FILE}" "${START_TIME_FILE}" 2>/dev/null || true
        return 1
    fi
}

stop_easytier() {
    local pid="" i=1
    echo_date "⏹️ 正在停止 EasyTier..."

    clear_cron
    clear_firewall

    if [ -f "${PID_FILE}" ]; then
        pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
        if [ -n "${pid}" ] && kill -0 "${pid}" 2>/dev/null; then
            kill "${pid}" 2>/dev/null || true
            while [ "${i}" -le 10 ]; do
                if ! kill -0 "${pid}" 2>/dev/null; then
                    break
                fi
                sleep 1
                i=$((i + 1))
            done
            if kill -0 "${pid}" 2>/dev/null; then
                echo_date "⚠️ 进程未正常退出，强制终止..."
                kill -9 "${pid}" 2>/dev/null || true
                sleep 1
            fi
            if kill -0 "${pid}" 2>/dev/null; then
                echo_date "❌ EasyTier 停止失败 (PID ${pid} 仍存在)"
                return 1
            fi
        fi
        rm -f "${PID_FILE}" 2>/dev/null || true
    fi

    cleanup_stray_core_pids

    rm -f "${START_TIME_FILE}" 2>/dev/null || true
    rm -rf "${CONNINFO_CACHE_DIR}" 2>/dev/null || true
    dbus set easytier_enable="0" 2>/dev/null || true
    echo_date "✅ EasyTier 已停止"
    return 0
}

run_logged() {
    local out rc
    out=$("$@" 2>&1)
    rc=$?
    if [ -n "${out}" ]; then
        printf '%s\n' "${out}" >> "${LOG_FILE}"
    fi
    return "${rc}"
}

handle_web_error() {
    echo_date "❌ 操作失败: $1" >> "${LOG_FILE}"
    echo "XU6J03M6" >> "${LOG_FILE}"
    http_response "$1"
    unset_lock
    exit 1
}

# Fast status endpoint — handle before lock & log writes
if [ "${OPERATION}" = "status" ]; then
    check_status
    exit 0
fi

# Web submit path (called from httpdb with web_submit arg)
if [ "${WEB_SUBMIT}" = "web_submit" ]; then
    ensure_log_dir
    set_lock
    : > "${LOG_FILE}"
    echo_date "========= EasyTier 操作开始 (${OPERATION}) =========" >> "${LOG_FILE}"

    case "${OPERATION}" in
        save_config)
            if run_logged save_config; then
                echo_date "✅ 配置保存成功" >> "${LOG_FILE}"
            else
                handle_web_error "配置保存失败"
            fi
            ;;
        save_autostart)
            if run_logged save_autostart_config; then
                echo_date "✅ 自启动配置保存成功" >> "${LOG_FILE}"
            else
                handle_web_error "自启动配置保存失败"
            fi
            ;;
        check_config)
            if run_logged save_config && run_logged validate_toml_file "${CONFIG_FILE}"; then
                echo_date "✅ 配置校验成功" >> "${LOG_FILE}"
            else
                handle_web_error "配置校验失败"
            fi
            ;;
        start)
            if ! run_logged save_config; then
                handle_web_error "配置保存失败，无法启动服务"
            fi
            eval "$(dbus export easytier_ 2>/dev/null)" || true
            if run_logged start_easytier; then
                echo_date "✅ 服务启动成功" >> "${LOG_FILE}"
            else
                handle_web_error "服务启动失败"
            fi
            ;;
        stop)
            if run_logged stop_easytier; then
                echo_date "✅ 服务停止成功" >> "${LOG_FILE}"
            else
                handle_web_error "服务停止失败"
            fi
            ;;
        restart)
            if ! run_logged save_config; then
                handle_web_error "配置保存失败，无法重启服务"
            fi
            eval "$(dbus export easytier_ 2>/dev/null)" || true
            if run_logged stop_easytier && run_logged start_easytier; then
                echo_date "✅ 服务重启成功" >> "${LOG_FILE}"
            else
                handle_web_error "服务重启失败"
            fi
            ;;
        clear_runtime_log)
            : > "${RUNTIME_LOG}" 2>/dev/null || true
            echo_date "✅ 运行日志已清空" >> "${LOG_FILE}"
            ;;
        *)
            handle_web_error "未知的操作: ${OPERATION}"
            ;;
    esac

    echo_date "✅ Web操作完成" >> "${LOG_FILE}"
    echo "XU6J03M6" >> "${LOG_FILE}"
    http_response "success"
    unset_lock
    exit 0
fi

# Direct CLI / init.d / cron invocation
case "${OPERATION}" in
    start)
        if ! acquire_lock_wait 30; then
            ensure_log_dir
            echo_date "⚠️ start 等待锁超时，跳过本次操作" >> "${LOG_FILE}"
            exit 1
        fi
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        start_easytier
        rc=$?
        unset_lock
        exit "${rc}"
        ;;
    stop)
        if ! acquire_lock_wait 30; then
            ensure_log_dir
            echo_date "⚠️ stop 等待锁超时，跳过本次操作" >> "${LOG_FILE}"
            exit 1
        fi
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        stop_easytier
        rc=$?
        unset_lock
        exit "${rc}"
        ;;
    restart)
        if ! acquire_lock_wait 30; then
            ensure_log_dir
            echo_date "⚠️ restart 等待锁超时，跳过本次操作" >> "${LOG_FILE}"
            exit 1
        fi
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        stop_easytier && start_easytier
        rc=$?
        unset_lock
        exit "${rc}"
        ;;
    boot_start)
        if ! acquire_lock_wait 30; then
            ensure_log_dir
            echo_date "⚠️ boot_start 等待锁超时，跳过本次操作" >> "${LOG_FILE}"
            exit 1
        fi
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        rc=0
        if is_running; then
            ensure_log_dir
            run_logged cleanup_stray_core_pids "$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')"
        else
            auto_flag="${easytier_autostart}"
            [ -z "${auto_flag}" ] && auto_flag="${easytier_enable:-0}"
            if [ "${auto_flag}" = "1" ]; then
                ensure_log_dir
                run_logged start_easytier
                rc=$?
            fi
        fi
        unset_lock
        exit "${rc}"
        ;;
    start_nat)
        if ! acquire_lock_wait 30; then
            ensure_log_dir
            echo_date "⚠️ start_nat 等待锁超时，跳过本次操作" >> "${LOG_FILE}"
            exit 1
        fi
        eval "$(dbus export easytier_ 2>/dev/null)" || true
        rc=0
        if is_running; then
            ensure_log_dir
            run_logged cleanup_stray_core_pids "$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')"
            run_logged apply_firewall
            rc=$?
        else
            auto_flag="${easytier_autostart:-0}"
            if [ "${auto_flag}" = "1" ]; then
                ensure_log_dir
                run_logged start_easytier
                rc=$?
            fi
        fi
        unset_lock
        exit "${rc}"
        ;;
    save_config)
        save_config
        exit $?
        ;;
    save_autostart)
        save_autostart_config
        exit $?
        ;;
    logrotate)
        rotate_runtime_log
        exit 0
        ;;
    maintain)
        rotate_runtime_log
        guard_process
        exit 0
        ;;
    watchdog)
        run_watchdog
        exit $?
        ;;
    *)
        echo "Usage: $0 {status|start|stop|restart|boot_start|start_nat|save_config|save_autostart|logrotate|maintain|watchdog}"
        exit 1
        ;;
esac

#!/bin/sh
# shellcheck disable=SC3043,SC2154

# EasyTier status & diagnostics API script for KoolCenter Software Center
# Writes structured files under /tmp/upload/ (served via /_temp/) and returns "ok".

if [ -f /koolshare/scripts/base.sh ]; then
    . /koolshare/scripts/base.sh
fi
export PATH="${PATH:+${PATH}:}/koolshare/bin:/koolshare/scripts:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

if ! type http_response >/dev/null 2>&1; then
    eval 'http_response() { echo "$1"; }'
fi

CONFIG_FILE="/koolshare/configs/easytier.toml"
EASYTIER_BIN="/koolshare/bin/easytier-core"
EASYTIER_CLI="/koolshare/bin/easytier-cli"
PID_FILE="/var/run/easytier.pid"
START_TIME_FILE="/tmp/easytier_start_time"
CORE_VER_CACHE="/tmp/easytier_core.ver"
UPLOAD_DIR="/tmp/upload"
STATUS_JSON="${UPLOAD_DIR}/easytier_status.json"
CONNINFO_TXT="${UPLOAD_DIR}/easytier_conninfo.txt"
RUNTIME_LOG="${UPLOAD_DIR}/easytier_runtime.log"
RUNTIME_VIEW="${UPLOAD_DIR}/easytier_runtime_view.txt"
CONNINFO_CACHE_DIR="/tmp/easytier_conninfo"
CONNINFO_CACHE_TTL=3

case "$1" in
    ''|*[!0-9]*)
        OPERATION="$1"
        ARG_PARAM="$2"
        ;;
    *)
        OPERATION="$2"
        ARG_PARAM="$3"
        ;;
esac

eval "$(dbus export easytier_ 2>/dev/null)" || true
mkdir -p "${UPLOAD_DIR}" 2>/dev/null || true

json_escape() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/	/\\t/g' | tr -d '\r' | awk '{printf "%s%s", (NR>1 ? "\\n" : ""), $0}'
}

format_uptime() {
    local raw start_ts now elapsed days hours mins secs
    [ -s "${START_TIME_FILE}" ] || { echo ""; return; }
    raw=$(cat "${START_TIME_FILE}" 2>/dev/null | tr -d ' \r\n')
    case "${raw}" in
        up:*)
            start_ts=$(printf '%s' "${raw#up:}" | tr -dc '0-9')
            [ -n "${start_ts}" ] || { echo ""; return; }
            [ -r /proc/uptime ] || { echo ""; return; }
            now=$(cut -d. -f1 /proc/uptime 2>/dev/null | tr -dc '0-9')
            [ -n "${now}" ] || { echo ""; return; }
            elapsed=$((now - start_ts))
            ;;
        *)
            start_ts=$(printf '%s' "${raw}" | tr -dc '0-9')
            [ -n "${start_ts}" ] || { echo ""; return; }
            now=$(date +%s 2>/dev/null)
            [ -n "${now}" ] || { echo ""; return; }
            elapsed=$((now - start_ts))
            ;;
    esac
    [ "${elapsed}" -lt 0 ] && elapsed=0
    days=$((elapsed / 86400))
    hours=$(((elapsed % 86400) / 3600))
    mins=$(((elapsed % 3600) / 60))
    secs=$((elapsed % 60))
    if [ "${days}" -gt 0 ]; then
        printf '%d天 %02d小时%02d分%02d秒' "${days}" "${hours}" "${mins}" "${secs}"
    else
        printf '%02d小时%02d分%02d秒' "${hours}" "${mins}" "${secs}"
    fi
}

get_core_version() {
    local ver=""
    if [ -s "${CORE_VER_CACHE}" ]; then
        ver=$(cat "${CORE_VER_CACHE}" 2>/dev/null | tr -d '\r\n')
    fi
    if [ -z "${ver}" ] && [ -x "${EASYTIER_BIN}" ]; then
        ver=$("${EASYTIER_BIN}" -V 2>/dev/null | awk '{print $NF}' | tr -d '\r\n~')
        [ -n "${ver}" ] && printf '%s\n' "${ver}" > "${CORE_VER_CACHE}" 2>/dev/null || true
    fi
    [ -z "${ver}" ] && ver="${easytier_core_version:-unknown}"
    echo "${ver}"
}

get_model_name() {
    local m="" nv=""
    if type nvram >/dev/null 2>&1; then
        nv="nvram"
    elif [ -x /bin/nvram ]; then
        nv="/bin/nvram"
    elif [ -x /usr/sbin/nvram ]; then
        nv="/usr/sbin/nvram"
    fi
    if [ -n "${nv}" ]; then
        m=$("${nv}" get odmpid 2>/dev/null)
        [ -z "${m}" ] && m=$("${nv}" get productid 2>/dev/null)
    fi
    [ -z "${m}" ] && m="${easytier_model}"
    [ -z "${m}" ] && m="unknown"
    echo "${m}"
}

resolve_tun_name() {
    local mode="${easytier_startup_mode:-cmd}"
    local name="" candidate
    if [ "${mode}" = "config" ] && [ -s "${CONFIG_FILE}" ]; then
        name=$(grep -E '^[[:space:]]*dev_name[[:space:]]*=' "${CONFIG_FILE}" 2>/dev/null | head -n 1 | awk -F'=' '{print $2}' | tr -d " '\"\\r")
    else
        name=$(printf '%s' "${easytier_tunname}" | tr -d ' \r\n')
    fi
    if [ -n "${name}" ] && [ -d "/sys/class/net/${name}" ]; then
        echo "${name}"
        return
    fi
    if [ -d "/sys/class/net/tun0" ]; then
        echo "tun0"
        return
    fi
    for candidate in /sys/class/net/tun*; do
        if [ -d "${candidate}" ]; then
            basename "${candidate}"
            return
        fi
    done
    echo "${name:-tun0}"
}

resolve_rpc_addr() {
    local mode="${easytier_startup_mode:-cmd}"
    local raw=""
    if [ "${mode}" = "config" ] && [ -s "${CONFIG_FILE}" ]; then
        raw=$(grep -E '^[[:space:]]*rpc_portal[[:space:]]*=' "${CONFIG_FILE}" 2>/dev/null | head -n 1 | awk -F'=' '{print $2}' | tr -d " '\"\\r")
    else
        raw="${easytier_rpc_portal}"
    fi
    raw=$(printf '%s' "${raw}" | tr -d ' \r\n')
    [ -z "${raw}" ] && raw="15888"
    case "${raw}" in
        0)
            echo "127.0.0.1:15888"
            ;;
        0.0.0.0:*)
            echo "127.0.0.1:${raw#0.0.0.0:}"
            ;;
        *:*)
            echo "${raw}"
            ;;
        *)
            case "${raw}" in
                *[!0-9]*) echo "127.0.0.1:15888" ;;
                *) echo "127.0.0.1:${raw}" ;;
            esac
            ;;
    esac
}

write_status_json() {
    local pid="" state="stopped" running="false" uptime="" ram=""
    local core_ver pkg_ver pkg_arch model startup_mode
    local tun_name tun_exists="false" tun_ip="" tun_mtu="" tun_rx="0" tun_tx="0"
    local tmp_json="${STATUS_JSON}.tmp"

    if [ -f "${PID_FILE}" ]; then
        pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
        if [ -n "${pid}" ] && kill -0 "${pid}" 2>/dev/null; then
            state="running"
            running="true"
            uptime=$(format_uptime)
            if [ -r "/proc/${pid}/status" ]; then
                ram=$(awk '/^VmRSS:/ {printf "%.2f MB", $2/1024}' "/proc/${pid}/status" 2>/dev/null)
            fi
        else
            state="abnormal"
        fi
    fi

    core_ver=$(get_core_version)
    pkg_ver="${easytier_version:-2.6.4-2}"
    pkg_arch="${easytier_pkg_arch:-unknown}"
    model=$(get_model_name)
    startup_mode="${easytier_startup_mode:-cmd}"
    tun_name=$(resolve_tun_name)

    if [ -d "/sys/class/net/${tun_name}" ]; then
        tun_exists="true"
        tun_mtu=$(cat "/sys/class/net/${tun_name}/mtu" 2>/dev/null | tr -d '\r\n')
        tun_rx=$(cat "/sys/class/net/${tun_name}/statistics/rx_bytes" 2>/dev/null | tr -dc '0-9')
        tun_tx=$(cat "/sys/class/net/${tun_name}/statistics/tx_bytes" 2>/dev/null | tr -dc '0-9')
        [ -z "${tun_rx}" ] && tun_rx=0
        [ -z "${tun_tx}" ] && tun_tx=0
        if type ip >/dev/null 2>&1; then
            tun_ip=$(ip -4 addr show "${tun_name}" 2>/dev/null | awk '/inet / {print $2; exit}')
        fi
        if [ -z "${tun_ip}" ] && type ifconfig >/dev/null 2>&1; then
            tun_ip=$(ifconfig "${tun_name}" 2>/dev/null | sed -n 's/.*inet addr:\([0-9.]*\).*/\1/p' | head -n 1)
        fi
    fi

    cat > "${tmp_json}" <<EOF
{
  "running": ${running},
  "state": "$(json_escape "${state}")",
  "pid": "$(json_escape "${pid}")",
  "uptime": "$(json_escape "${uptime}")",
  "ram": "$(json_escape "${ram}")",
  "core_version": "$(json_escape "${core_ver}")",
  "pkg_version": "$(json_escape "${pkg_ver}")",
  "pkg_arch": "$(json_escape "${pkg_arch}")",
  "model": "$(json_escape "${model}")",
  "startup_mode": "$(json_escape "${startup_mode}")",
  "autostart": "$(json_escape "${easytier_autostart:-0}")",
  "tun": {
    "exists": ${tun_exists},
    "name": "$(json_escape "${tun_name}")",
    "ip": "$(json_escape "${tun_ip}")",
    "mtu": "$(json_escape "${tun_mtu}")",
    "rx_bytes": ${tun_rx},
    "tx_bytes": ${tun_tx}
  }
}
EOF
    [ -f "${UPLOAD_DIR}/easytier_log.txt" ] || printf '暂无插件操作日志。\n' > "${UPLOAD_DIR}/easytier_log.txt" 2>/dev/null || true
    mv -f "${tmp_json}" "${STATUS_JSON}"
}

write_conninfo() {
    local part="${easytier_conninfo_part:-${ARG_PARAM:-node}}"
    local force="${easytier_conninfo_force:-0}"
    local pid="" cache_file="" now ts cached_age subcmd rpc_addr out=""

    case "${part}" in
        node) subcmd="node" ;;
        peer) subcmd="peer" ;;
        route) subcmd="route" ;;
        connector) subcmd="connector" ;;
        stun) subcmd="stun" ;;
        peer_center) subcmd="peer-center" ;;
        vpn_portal) subcmd="vpn-portal" ;;
        proxy) subcmd="proxy" ;;
        acl) subcmd="acl stats" ;;
        mapped_listener) subcmd="mapped-listener" ;;
        stats) subcmd="stats" ;;
        cmdline) subcmd="cmdline" ;;
        *)
            printf '未知查询分区: %s\n' "${part}" > "${CONNINFO_TXT}"
            return 0
            ;;
    esac

    if [ -f "${PID_FILE}" ]; then
        pid=$(cat "${PID_FILE}" 2>/dev/null | tr -d ' \r\n')
    fi

    if [ -z "${pid}" ] || ! kill -0 "${pid}" 2>/dev/null; then
        printf 'EasyTier 当前未运行，请先启动服务后再查看连接诊断。\n' > "${CONNINFO_TXT}"
        rm -rf "${CONNINFO_CACHE_DIR}" 2>/dev/null || true
        return 0
    fi

    if [ "${part}" = "cmdline" ]; then
        if [ -r "/proc/${pid}/cmdline" ]; then
            out=$(tr '\0' ' ' < "/proc/${pid}/cmdline" 2>/dev/null)
        else
            out="(无法读取 /proc/${pid}/cmdline)"
        fi
        printf '%s\n' "${out}" > "${CONNINFO_TXT}"
        if [ "${easytier_startup_mode}" = "config" ] && [ -s "${CONFIG_FILE}" ]; then
            printf '\n--- %s ---\n' "${CONFIG_FILE}" >> "${CONNINFO_TXT}"
            cat "${CONFIG_FILE}" >> "${CONNINFO_TXT}"
        fi
        return 0
    fi

    if [ ! -x "${EASYTIER_CLI}" ]; then
        printf '未找到 easytier-cli (%s)，当前安装包可能未包含 CLI 工具。\n' "${EASYTIER_CLI}" > "${CONNINFO_TXT}"
        return 0
    fi

    mkdir -p "${CONNINFO_CACHE_DIR}" 2>/dev/null || true
    cache_file="${CONNINFO_CACHE_DIR}/${part}"
    now=$(date +%s 2>/dev/null)

    if [ "${force}" != "1" ] && [ -s "${cache_file}" ] && [ -n "${now}" ]; then
        ts=$(head -n 1 "${cache_file}" 2>/dev/null | tr -dc '0-9')
        if [ -n "${ts}" ]; then
            cached_age=$((now - ts))
            if [ "${cached_age}" -ge 0 ] && [ "${cached_age}" -le "${CONNINFO_CACHE_TTL}" ]; then
                sed -n '2,$p' "${cache_file}" > "${CONNINFO_TXT}"
                return 0
            fi
        fi
    fi

    rpc_addr=$(resolve_rpc_addr)
    ESC=$(printf '\033')
    # shellcheck disable=SC2086
    out=$("${EASYTIER_CLI}" -p "${rpc_addr}" ${subcmd} 2>&1 | sed "s/${ESC}\[[0-9;]*m//g")
    if [ -n "${now}" ]; then
        {
            printf '%s\n' "${now}"
            printf '%s\n' "${out}"
        } > "${cache_file}" 2>/dev/null || true
    fi
    printf '%s\n' "${out}" > "${CONNINFO_TXT}"
}

write_runtime_view() {
    local ESC
    ESC=$(printf '\033')
    if [ -s "${RUNTIME_LOG}" ]; then
        tail -n 400 "${RUNTIME_LOG}" 2>/dev/null | sed "s/${ESC}\[[0-9;]*m//g" > "${RUNTIME_VIEW}.tmp"
        mv -f "${RUNTIME_VIEW}.tmp" "${RUNTIME_VIEW}"
    else
        printf '暂无核心运行日志。\n' > "${RUNTIME_VIEW}"
    fi
}

case "${OPERATION}" in
    status|"")
        write_status_json
        http_response "ok"
        ;;
    conninfo)
        write_conninfo
        http_response "ok"
        ;;
    runtime_log)
        write_runtime_view
        http_response "ok"
        ;;
    *)
        http_response "unknown"
        exit 1
        ;;
esac

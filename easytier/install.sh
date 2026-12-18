#!/bin/sh
# shellcheck disable=SC3043

# EasyTier plugin installer for KoolCenter / Asuswrt-Merlin Software Center
# Supports: arm64 (aarch64) and arm32 (armv7)

. /koolshare/scripts/base.sh
NEW_PATH=$(echo "$PATH" | tr ':' '\n' | sed '/opt/d;/mmc/d' | awk '!a[$0]++' | tr '\n' ':' | sed '$ s/:$//')
export PATH="${NEW_PATH}"

if ! type echo_date >/dev/null 2>&1; then
    eval 'echo_date() { echo "【$(date +"%Y年%m月%d日 %H:%M:%S")】: $*"; }'
fi

PKG_VERSION="2.6.4-2"
PKG_ARCH="arm64"
DIR=$(cd "$(dirname "$0")" && pwd)
MODEL=""
FW_TYPE_NAME=""
WAS_RUNNING=0

cleanup_install_tmp() {
    case "${DIR}" in
        /tmp/easytier*)
            if [ "${DIR}" != "/tmp" ] && [ "${DIR}" != "/tmp/" ]; then
                rm -rf "${DIR}" >/dev/null 2>&1
            fi
            ;;
    esac
}

exit_install() {
    local state="${1:-0}"
    cleanup_install_tmp
    if [ "${state}" = "1" ]; then
        echo_date "❌ EasyTier 安装失败，已退出安装！"
        exit 1
    fi
    exit 0
}

get_model() {
    local ODMPID
    local PRODUCTID
    ODMPID=$(nvram get odmpid 2>/dev/null)
    PRODUCTID=$(nvram get productid 2>/dev/null)
    if [ -n "${ODMPID}" ]; then
        MODEL="${ODMPID}"
    else
        MODEL="${PRODUCTID}"
    fi
    case "${MODEL}" in
        TUF-BE6500|TUF_BE6500) MODEL="TUF_6500" ;;
    esac
    [ -z "${MODEL}" ] && MODEL="unknown"
}

get_fw_type() {
    local KS_TAG
    KS_TAG=$(nvram get extendno 2>/dev/null | grep -E "_kool")
    if [ -d "/koolshare" ]; then
        if [ -n "${KS_TAG}" ]; then
            FW_TYPE_NAME="koolcenter官改固件"
        else
            FW_TYPE_NAME="koolcenter梅林改版固件"
        fi
    else
        if uname -o 2>/dev/null | grep -q "Merlin"; then
            FW_TYPE_NAME="梅林原版固件"
        else
            FW_TYPE_NAME="华硕官方固件"
        fi
    fi
}

platform_test() {
    if [ -d "/koolshare" ] && [ -x "/koolshare/bin/httpdb" ] && [ -x "/usr/bin/skipd" ]; then
        echo_date "机型：${MODEL} ${FW_TYPE_NAME} 符合软件中心环境要求，开始检查架构兼容性..."
    else
        echo_date "❌ 未检测到 KoolCenter 软件中心环境 (/koolshare/bin/httpdb 或 /usr/bin/skipd)！"
        exit_install 1
    fi

    ROT_ARCH=$(uname -m)
    KEL_VERS=$(uname -r)

    case "${PKG_ARCH}" in
        arm64)
            if [ "${ROT_ARCH}" = "aarch64" ]; then
                echo_date "✅ 内核：${KEL_VERS}，架构：${ROT_ARCH}，安装 easytier_${PKG_ARCH}！"
            else
                echo_date "❌ 当前路由器架构 (${ROT_ARCH}) 不是 64 位 ARM，请改用 easytier_arm32.tar.gz！"
                exit_install 1
            fi
            ;;
        arm32)
            case "${ROT_ARCH}" in
                armv7l|armv7)
                    echo_date "✅ 内核：${KEL_VERS}，架构：${ROT_ARCH}，安装 easytier_${PKG_ARCH}！"
                    ;;
                aarch64)
                    echo_date "❌ 当前路由器为 64 位架构 (${ROT_ARCH})，请改用 easytier_arm64.tar.gz！"
                    exit_install 1
                    ;;
                *)
                    echo_date "❌ 架构：${ROT_ARCH}，easytier_${PKG_ARCH} 不适用于该架构！"
                    exit_install 1
                    ;;
            esac
            ;;
        *)
            echo_date "❌ 未知包架构标识: ${PKG_ARCH}"
            exit_install 1
            ;;
    esac
}

check_space() {
    local avail_kb pkg_kb required_kb
    avail_kb=$(df -k /koolshare 2>/dev/null | tail -n 1 | awk '{print $(NF-2)}')
    pkg_kb=$(du -sk "${DIR}" 2>/dev/null | awk '{print $1}')
    [ -z "${avail_kb}" ] && return 0
    [ -z "${pkg_kb}" ] && pkg_kb=4096
    required_kb=$((pkg_kb + 2048))
    case "${avail_kb}" in
        ''|*[!0-9]*) return 0 ;;
    esac
    if [ "${avail_kb}" -lt "${required_kb}" ]; then
        echo_date "⚠️ 警告：/koolshare 可用空间 (${avail_kb} KB) 低于建议空间 (${required_kb} KB)，如安装失败请清理 JFFS！"
    else
        echo_date "空间检查通过：可用 ${avail_kb} KB (需要约 ${required_kb} KB)"
    fi
}

set_skin() {
    local UI_TYPE="ASUSWRT"
    local SC_SKIN TS_FLAG ROG_FLAG TUF_FLAG WRT_FLAG
    SC_SKIN=$(nvram get sc_skin 2>/dev/null)
    TS_FLAG=$(grep -o "2ED9C3" /www/css/difference.css 2>/dev/null | head -n 1)
    ROG_FLAG=$(grep -A1 "\.tab_NW:hover{" /www/form_style.css 2>/dev/null | grep "background" | sed 's/,//g' | grep -o "2071044")
    TUF_FLAG=$(grep -A1 "\.tab_NW:hover{" /www/form_style.css 2>/dev/null | grep "background" | sed 's/,//g' | grep -o "D0982C")
    WRT_FLAG=$(grep -A1 "\.tab_NW:hover{" /www/form_style.css 2>/dev/null | grep "background" | sed 's/,//g' | grep -o "4F5B5F")
    if [ -n "${TS_FLAG}" ]; then
        UI_TYPE="TS"
    else
        [ -n "${TUF_FLAG}" ] && UI_TYPE="TUF"
        [ -n "${ROG_FLAG}" ] && UI_TYPE="ROG"
        [ -n "${WRT_FLAG}" ] && UI_TYPE="ASUSWRT"
    fi
    if [ -z "${SC_SKIN}" ] || [ "${SC_SKIN}" != "${UI_TYPE}" ]; then
        nvram set sc_skin="${UI_TYPE}" 2>/dev/null || true
        nvram commit 2>/dev/null || true
    fi
}

set_dbus_default() {
    local key="$1"
    local val="$2"
    local cur
    cur=$(dbus get "${key}" 2>/dev/null)
    if [ -z "${cur}" ]; then
        dbus set "${key}=${val}" >/dev/null 2>&1
    fi
}

install_now() {
    local PID_FILE="/var/run/easytier.pid"
    local CORE_VER=""

    if [ -f "${PID_FILE}" ] && kill -0 "$(cat "${PID_FILE}" 2>/dev/null)" 2>/dev/null; then
        WAS_RUNNING=1
        echo_date "检测到 EasyTier 正在运行，先安全停止服务..."
        if [ -x "/koolshare/scripts/easytier_config.sh" ]; then
            sh /koolshare/scripts/easytier_config.sh stop >/dev/null 2>&1 || true
        fi
    fi

    mkdir -p /koolshare/bin /koolshare/scripts /koolshare/webs /koolshare/res /koolshare/init.d /koolshare/configs

    echo_date "安装核心二进制文件..."
    if [ ! -f "${DIR}/bin/easytier-core" ]; then
        echo_date "❌ 安装包缺少 bin/easytier-core！"
        exit_install 1
    fi
    cp -f "${DIR}/bin/easytier-core" /koolshare/bin/easytier-core
    chmod 755 /koolshare/bin/easytier-core

    if [ -f "${DIR}/bin/easytier-cli" ]; then
        cp -f "${DIR}/bin/easytier-cli" /koolshare/bin/easytier-cli
        chmod 755 /koolshare/bin/easytier-cli
    fi

    CORE_VER=$(/koolshare/bin/easytier-core -V 2>/dev/null | awk '{print $NF}' | tr -d '\r\n~')
    if [ -z "${CORE_VER}" ]; then
        CORE_VER=$(/koolshare/bin/easytier-core --version 2>/dev/null | head -n 1 | awk '{print $NF}' | tr -d '\r\n~')
    fi
    if [ -z "${CORE_VER}" ]; then
        echo_date "⚠️ 警告：无法从 easytier-core -V 获取版本号，请确认二进制与路由器架构匹配。"
        CORE_VER="unknown"
    else
        echo_date "✅ 核心版本验证通过: easytier-core ${CORE_VER}"
    fi

    echo_date "安装控制脚本与 Web 界面..."
    cp -f "${DIR}/scripts/easytier_config.sh" /koolshare/scripts/easytier_config.sh
    cp -f "${DIR}/scripts/easytier_status.sh" /koolshare/scripts/easytier_status.sh
    cp -f "${DIR}/uninstall.sh" /koolshare/scripts/uninstall_easytier.sh
    chmod 755 /koolshare/scripts/easytier_config.sh /koolshare/scripts/easytier_status.sh /koolshare/scripts/uninstall_easytier.sh

    cp -f "${DIR}/webs/Module_easytier.asp" /koolshare/webs/Module_easytier.asp
    if [ -f "${DIR}/res/icon-easytier.png" ]; then
        cp -f "${DIR}/res/icon-easytier.png" /koolshare/res/icon-easytier.png
    fi
    if [ -f "${DIR}/config.json.js" ]; then
        cp -f "${DIR}/config.json.js" /koolshare/configs/easytier_meta.json
    fi

    # 兼容迁移旧版 easytier.conf -> easytier.toml（不覆盖已有配置文件）
    if [ ! -f /koolshare/configs/easytier.toml ] && [ -s /koolshare/configs/easytier.conf ]; then
        cp -f /koolshare/configs/easytier.conf /koolshare/configs/easytier.toml
        chmod 600 /koolshare/configs/easytier.toml
    fi

    echo_date "配置开机自启与 NAT 触发脚本..."
    rm -f /koolshare/init.d/*easytier.sh
    cat > /koolshare/init.d/S99easytier.sh << 'EOF'
#!/bin/sh
# shellcheck disable=SC3043
if [ -x /koolshare/scripts/easytier_config.sh ]; then
    /koolshare/scripts/easytier_config.sh boot_start
fi
EOF
    cat > /koolshare/init.d/N99easytier.sh << 'EOF'
#!/bin/sh
# shellcheck disable=SC3043
if [ -x /koolshare/scripts/easytier_config.sh ]; then
    /koolshare/scripts/easytier_config.sh start_nat
fi
EOF
    chmod 755 /koolshare/init.d/S99easytier.sh /koolshare/init.d/N99easytier.sh

    echo_date "注册软件中心信息并初始化默认配置..."
    dbus set softcenter_module_easytier_version="${PKG_VERSION}"
    dbus set softcenter_module_easytier_install="1"
    dbus set softcenter_module_easytier_name="easytier"
    dbus set softcenter_module_easytier_title="EasyTier"
    dbus set softcenter_module_easytier_description="简单、安全、去中心化的内网穿透 VPN 组网方案"

    dbus set easytier_version="${PKG_VERSION}"
    dbus set easytier_pkg_arch="${PKG_ARCH}"
    dbus set easytier_core_version="${CORE_VER}"
    dbus set easytier_model="${MODEL}"

    set_dbus_default "easytier_enable" "0"
    set_dbus_default "easytier_autostart" "0"
    set_dbus_default "easytier_startup_mode" "cmd"
    set_dbus_default "easytier_listener_mode" "ON"
    set_dbus_default "easytier_tcp_port" "11010"
    set_dbus_default "easytier_rpc_portal" "15888"
    set_dbus_default "easytier_auto_firewall" "1"
    set_dbus_default "easytier_fw_tun_input" "1"
    set_dbus_default "easytier_fw_et_to_lan" "1"
    set_dbus_default "easytier_fw_lan_to_et" "1"
    set_dbus_default "easytier_fw_et_to_wan" "0"
    set_dbus_default "easytier_fw_masq" "1"
    set_dbus_default "easytier_fw_wan_ports" "1"
    set_dbus_default "easytier_log_level" "warn"
    set_dbus_default "easytier_check_interval" "2"

    set_skin

    if [ "${WAS_RUNNING}" = "1" ]; then
        echo_date "重新启动 EasyTier 服务..."
        sh /koolshare/scripts/easytier_config.sh start >/dev/null 2>&1 || true
    fi

    echo_date "✅ EasyTier v${PKG_VERSION} (${PKG_ARCH}) 安装成功！"
    echo_date "请访问软件中心 -> EasyTier (Module_easytier.asp) 进行配置。"
    exit_install 0
}

main() {
    echo_date "======================================================="
    echo_date "开始安装 EasyTier v${PKG_VERSION} (${PKG_ARCH}) ..."
    get_model
    get_fw_type
    platform_test
    check_space
    install_now
}

main "$@"

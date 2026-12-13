#!/bin/sh
# shellcheck disable=SC3043

# EasyTier plugin uninstaller for KoolCenter / Asuswrt-Merlin Software Center

. /koolshare/scripts/base.sh
export PATH="${PATH:+${PATH}:}/koolshare/bin:/koolshare/scripts:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

if ! type echo_date >/dev/null 2>&1; then
    eval 'echo_date() { echo "【$(date +"%Y年%m月%d日 %H:%M:%S")】: $*"; }'
fi

remove_dbus_prefix() {
    local prefix="$1"
    local line key
    dbus list "${prefix}" 2>/dev/null | while IFS= read -r line; do
        [ -n "${line}" ] || continue
        key=${line%%=*}
        [ -n "${key}" ] || continue
        dbus remove "${key}" >/dev/null 2>&1 || true
    done
}

echo_date "正在停止 EasyTier 服务并清理防火墙规则..."
if [ -x /koolshare/scripts/easytier_config.sh ]; then
    sh /koolshare/scripts/easytier_config.sh stop >/dev/null 2>&1 || true
fi

echo_date "正在移除定时任务..."
cru d easytier_watch >/dev/null 2>&1 || true
cru d easytier_logrotate >/dev/null 2>&1 || true
cru d easytier_check >/dev/null 2>&1 || true

echo_date "正在删除插件文件..."
rm -f /koolshare/bin/easytier-core
rm -f /koolshare/bin/easytier-cli
rm -f /koolshare/scripts/easytier_config.sh
rm -f /koolshare/scripts/easytier_status.sh
rm -f /koolshare/webs/Module_easytier.asp
rm -f /koolshare/res/icon-easytier.png
rm -f /koolshare/init.d/*easytier.sh
rm -f /koolshare/configs/easytier.toml
rm -f /koolshare/configs/easytier.conf
rm -f /koolshare/configs/et_machine_id
rm -f /koolshare/configs/easytier_meta.json

echo_date "正在清理运行时临时文件..."
rm -rf /tmp/easytier_conninfo
rm -f /tmp/upload/easytier_log.txt \
    /tmp/upload/easytier_runtime.log \
    /tmp/upload/easytier_runtime_view.txt \
    /tmp/upload/easytier_status.json \
    /tmp/upload/easytier_conninfo.txt \
    /tmp/easytier_start_time \
    /tmp/easytier_core.ver \
    /tmp/easytier_fw_state \
    /var/run/easytier.pid \
    /var/lock/easytier.lock

echo_date "正在清理软件中心 dbus 配置..."
remove_dbus_prefix "easytier_"
remove_dbus_prefix "softcenter_module_easytier"

echo_date "✅ EasyTier 已彻底卸载！"
rm -f /koolshare/scripts/uninstall_easytier.sh

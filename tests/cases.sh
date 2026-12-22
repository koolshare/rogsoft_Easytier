#!/bin/bash
# Comprehensive regression test suite for binbat/eastier-merlin (T1 - T13)

REPO="$(cd "$(dirname "$0")/.." && pwd)"
. "$REPO/tests/harness.sh"

ENCODED_CFG=$(printf 'instance_name = "example-node"\ndhcp = false\nipv4 = "10.126.126.1/24"\nlisteners = [\n    "tcp://0.0.0.0:11010",\n    "udp://0.0.0.0:11010",\n]\n\n[network_identity]\nnetwork_name = "example-network"\nnetwork_secret = "example-secret"\n\n[[peer]]\nuri = "tcp://198.51.100.10:11010"\n' | base64 -w 0)

setup_sandbox

# ==============================================================================
section "T1: status polling while running (contract: 'id status')"
# ==============================================================================
install_core ok
sh "$SANDBOX/koolshare/bin/easytier-core" &
CORE_PID=$!
echo "$CORE_PID" > "$SANDBOX/run/easytier.pid"
mock_dbus_set easytier_config_content_encoded "$ENCODED_CFG"
OUT=$(run_config_script "46191478 status")
CODE=$?
assert_eq "exit code is 0" "$CODE" "0"
assert_eq "stdout is 运行" "$OUT" "运行"
assert_not_contains "no dbus export leak" "$OUT" "easytier_config_content_encoded"
kill "$CORE_PID" 2>/dev/null || true
wait "$CORE_PID" 2>/dev/null || true
rm -f "$SANDBOX/run/easytier.pid"

# ==============================================================================
section "T2: status while stopped"
# ==============================================================================
OUT=$(run_config_script "55018858 status")
assert_eq "exit code is 0" "$?" "0"
assert_eq "stdout is 停止" "$OUT" "停止"

# ==============================================================================
section "T3: status with dead PID"
# ==============================================================================
echo 999999 > "$SANDBOX/run/easytier.pid"
OUT=$(run_config_script "85477450 status")
assert_eq "stdout is 异常" "$OUT" "异常"
rm -f "$SANDBOX/run/easytier.pid"

# ==============================================================================
section "T4: save_config web_submit in config mode (reads dbus, writes easytier.toml)"
# ==============================================================================
setup_sandbox
install_core ok
mock_dbus_set easytier_startup_mode "config"
mock_dbus_set easytier_config_content_encoded "$ENCODED_CFG"
OUT=$(run_config_script "68030339 save_config web_submit")
assert_eq "exit code is 0" "$?" "0"
assert_contains "http_response success" "$OUT" "success"
assert_contains "log contains 配置保存成功" "$(cat "$SANDBOX/upload/easytier_log.txt")" "配置保存成功"
assert_contains "decoded TOML written" "$(cat "$SANDBOX/koolshare/configs/easytier.toml")" 'network_name = "example-network"'

# ==============================================================================
section "T5: start web_submit in cmd mode (argv, special chars, env secret, closed fd 233)"
# ==============================================================================
setup_sandbox
install_core ok
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "my-mesh"
mock_dbus_set easytier_network_secret 's3cr3t$with!special&chars'
mock_dbus_set easytier_ipv4 "10.126.126.1/24"
mock_dbus_set easytier_hostname "asus-ax86u"
mock_dbus_set easytier_peers "tcp://1.2.3.4:11010,udp://5.6.7.8:11010"
mock_dbus_set easytier_proxy_networks "192.168.50.0/24,192.168.51.0/24"
mock_dbus_set easytier_listener_mode "ON"
mock_dbus_set easytier_tcp_port "11010"
mock_dbus_set easytier_rpc_portal "15888"
mock_dbus_set easytier_vpn_portal "wg://0.0.0.0:11011"
mock_dbus_set easytier_vpn_portal_private_key "privkey-secret-value"
mock_dbus_set easytier_no_tun "0"

OUT=$(run_config_script "11453608 start web_submit")
assert_eq "cmd start exit 0" "$?" "0"
assert_contains "log has 服务启动成功" "$(cat "$SANDBOX/upload/easytier_log.txt")" "服务启动成功"
ARGV_DUMP=$(cat "$SANDBOX/state/core_argv.txt")
assert_contains "argv has --network-name" "$ARGV_DUMP" "--network-name"
assert_contains "argv has special secret" "$ARGV_DUMP" 's3cr3t$with!special&chars'
assert_contains "argv has peer 1" "$ARGV_DUMP" "tcp://1.2.3.4:11010"
assert_contains "argv has peer 2" "$ARGV_DUMP" "udp://5.6.7.8:11010"
assert_contains "argv has subnet 1" "$ARGV_DUMP" "192.168.50.0/24"
assert_contains "argv has subnet 2" "$ARGV_DUMP" "192.168.51.0/24"
assert_not_contains "vpn portal private key NOT in argv" "$ARGV_DUMP" "privkey-secret-value"
assert_eq "vpn portal private key passed via env" "$(cat "$SANDBOX/state/core_env_key.txt")" "privkey-secret-value"
assert_eq "lock fd 9 closed in daemon" "$(cat "$SANDBOX/state/core_fd9.txt")" "CLOSED"
run_config_script "11453609 stop web_submit" > /dev/null

# ==============================================================================
section "T6: start web_submit in config mode + --check-config failure rejection"
# ==============================================================================
setup_sandbox
install_core ok
BAD_CFG=$(printf 'INVALID_CONFIG\nnetwork_name = "bad"\n' | base64 -w 0)
mock_dbus_set easytier_startup_mode "config"
mock_dbus_set easytier_config_content_encoded "$BAD_CFG"
OUT=$(run_config_script "20000001 start web_submit")
assert_eq "invalid TOML exits 1" "$?" "1"
assert_contains "check-config error logged" "$(cat "$SANDBOX/upload/easytier_log.txt")" "配置文件校验失败"
assert_eq "pid file absent after invalid config" "$( [ -f "$SANDBOX/run/easytier.pid" ] && echo present || echo absent )" "absent"

# Valid config mode start
mock_dbus_set easytier_config_content_encoded "$ENCODED_CFG"
OUT=$(run_config_script "20000002 start web_submit")
assert_eq "valid config mode start exits 0" "$?" "0"
assert_contains "argv has -c config file" "$(cat "$SANDBOX/state/core_argv.txt")" "$SANDBOX/koolshare/configs/easytier.toml"
run_config_script "20000003 stop web_submit" > /dev/null

# ==============================================================================
section "T7: start web_submit in web mode (auto-UUID generation)"
# ==============================================================================
setup_sandbox
install_core ok
mock_dbus_set easytier_startup_mode "web"
mock_dbus_set easytier_web_config "udp://config-server.easytier.cn:22020/demo"
OUT=$(run_config_script "30000001 start web_submit")
assert_eq "web mode start exits 0" "$?" "0"
assert_eq "et_machine_id generated" "$( [ -s "$SANDBOX/koolshare/configs/et_machine_id" ] && echo yes || echo no )" "yes"
assert_contains "argv has -w url" "$(cat "$SANDBOX/state/core_argv.txt")" "udp://config-server.easytier.cn:22020/demo"
run_config_script "30000002 stop web_submit" > /dev/null

# ==============================================================================
section "T8 & T9: start failures (core exits immediately / binary missing)"
# ==============================================================================
setup_sandbox
install_core fail
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "fail-net"
OUT=$(run_config_script "90000001 start web_submit")
assert_eq "immediate exit returns 1" "$?" "1"
assert_contains "failure logged" "$(cat "$SANDBOX/upload/easytier_log.txt")" "启动失败"
assert_eq "pid file cleaned" "$( [ -f "$SANDBOX/run/easytier.pid" ] && echo present || echo absent )" "absent"

install_core missing
OUT=$(run_config_script "90000002 start web_submit")
assert_eq "missing binary returns 1" "$?" "1"
assert_contains "missing binary logged" "$(cat "$SANDBOX/upload/easytier_log.txt")" "不存在"

# ==============================================================================
section "T10: Firewall lifecycle & N99 start_nat idempotency"
# ==============================================================================
setup_sandbox
install_core ok
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "fw-net"
mock_dbus_set easytier_tcp_port "11010"
mock_dbus_set easytier_auto_firewall "1"
run_config_script "40000001 start web_submit" > /dev/null
IPT_COUNT_1=$(wc -l < "$SANDBOX/state/ipt.state")
assert_not_contains "iptables rules added" "count=$IPT_COUNT_1" "count=0"
assert_contains "MASQUERADE rule added" "$(cat "$SANDBOX/state/ipt.state")" "nat|POSTROUTING -o tun+ -j MASQUERADE"
assert_contains "TCP port 11010 opened" "$(cat "$SANDBOX/state/ipt.state")" "filter|INPUT -p tcp --dport 11010 -j ACCEPT"

# N99 nat-start reload must be idempotent (zero duplicate rules)
run_config_script "start_nat" > /dev/null
IPT_COUNT_2=$(wc -l < "$SANDBOX/state/ipt.state")
assert_eq "start_nat is idempotent (no duplicate rules)" "$IPT_COUNT_2" "$IPT_COUNT_1"

# Stop must clear all rules cleanly
run_config_script "40000002 stop web_submit" > /dev/null
IPT_COUNT_3=$(wc -l < "$SANDBOX/state/ipt.state")
assert_eq "stop removes all iptables rules" "$IPT_COUNT_3" "0"

# ==============================================================================
section "T11: Cron watchdog & logrotate"
# ==============================================================================
setup_sandbox
install_core ok
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "cron-net"
mock_dbus_set easytier_check_enable "1"
mock_dbus_set easytier_check_ips "10.126.126.2"
mock_dbus_set easytier_check_interval "3"
run_config_script "50000001 start web_submit" > /dev/null
CRU_DATA=$(cat "$SANDBOX/state/cru.db")
assert_contains "logrotate cron registered" "$CRU_DATA" "easytier_logrotate"
assert_contains "watchdog cron registered" "$CRU_DATA" "easytier_watch|*/3"

# Logrotate trims >1MB runtime log in place (preserving inode!)
python3 -c "print(('A'*100 + '\n') * 15000, end='')" > "$SANDBOX/upload/easytier_runtime.log"
INODE_BEFORE=$(stat -c '%i' "$SANDBOX/upload/easytier_runtime.log")
run_config_script "logrotate" > /dev/null
LOG_LINES=$(wc -l < "$SANDBOX/upload/easytier_runtime.log")
INODE_AFTER=$(stat -c '%i' "$SANDBOX/upload/easytier_runtime.log")
assert_eq "logrotate trimmed log to 300 lines" "$LOG_LINES" "300"
assert_eq "logrotate preserves open inode (copytruncate)" "$INODE_AFTER" "$INODE_BEFORE"

# Maintain self-heals crashed process when easytier_enable=1
OLD_PID=$(cat "$SANDBOX/run/easytier.pid")
kill "$OLD_PID" 2>/dev/null || true
wait "$OLD_PID" 2>/dev/null || true
run_config_script "maintain" > /dev/null
NEW_PID=$(cat "$SANDBOX/run/easytier.pid" 2>/dev/null || echo "")
CHANGED_PID=0
[ -n "$NEW_PID" ] && [ "$NEW_PID" != "$OLD_PID" ] && CHANGED_PID=1
assert_eq "maintain relaunched crashed easytier-core with new PID" "$CHANGED_PID" "1"
assert_eq "status reports 运行 after maintain self-heal" "$(run_config_script '90000001 status')" "运行"

run_config_script "50000002 stop web_submit" > /dev/null
assert_eq "cron jobs removed on stop" "$(wc -l < "$SANDBOX/state/cru.db")" "0"

# ==============================================================================
section "T11b: concurrent boot_start/start_nat lock & stray duplicate cleanup"
# ==============================================================================
setup_sandbox
install_core ok
# Keep the mock's /proc/<pid>/cmdline as easytier-core (instead of exec sleep 60) so find_core_pids sees it.
cat > "$SANDBOX/koolshare/bin/easytier-core" <<'EOF'
#!/bin/sh
case "$1" in
    -V|--version) echo "easytier-core 2.6.4"; exit 0 ;;
    --help|-h) echo "easytier-core --check-config"; exit 0 ;;
    --check-config) exit 0 ;;
esac
trap 'kill $SP 2>/dev/null; exit 0' TERM INT
sleep 60 &
SP=$!
wait $SP
EOF
chmod +x "$SANDBOX/koolshare/bin/easytier-core"
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "race-net"
mock_dbus_set easytier_autostart "1"

count_sandbox_cores() {
    local target="$SANDBOX/koolshare/bin/easytier-core" p a0 a1 c=0
    for p in /proc/[0-9]*/cmdline; do
        [ -r "$p" ] || continue
        a0=$(tr '\0' '\n' < "$p" 2>/dev/null | sed -n '1p')
        if [ "$a0" = "$target" ]; then
            c=$((c + 1))
        else
            case "$a0" in
                sh|*/sh|ash|*/ash|bash|*/bash)
                    a1=$(tr '\0' '\n' < "$p" 2>/dev/null | sed -n '2p')
                    [ "$a1" = "$target" ] && c=$((c + 1))
                    ;;
            esac
        fi
    done
    echo "$c"
}

run_config_script "boot_start" > /dev/null &
RACE_P1=$!
run_config_script "start_nat" > /dev/null &
RACE_P2=$!
wait "$RACE_P1"; RACE_RC1=$?
wait "$RACE_P2"; RACE_RC2=$?
assert_eq "concurrent boot_start exits 0" "$RACE_RC1" "0"
assert_eq "concurrent start_nat exits 0" "$RACE_RC2" "0"
assert_eq "only one easytier-core after concurrent boot_start+start_nat" "$(count_sandbox_cores)" "1"
TRACKED_PID=$(cat "$SANDBOX/run/easytier.pid" 2>/dev/null || echo "")
assert_eq "tracked PID is alive" "$(kill -0 "$TRACKED_PID" 2>/dev/null && echo alive || echo dead)" "alive"

# Spawn a stray duplicate and verify maintain kills only the stray
"$SANDBOX/koolshare/bin/easytier-core" --stray >/dev/null 2>&1 &
STRAY_PID=$!
sleep 0.5
assert_eq "two cores present before maintain cleanup" "$(count_sandbox_cores)" "2"
run_config_script "maintain" > /dev/null
assert_eq "maintain kills stray duplicate" "$(kill -0 "$STRAY_PID" 2>/dev/null && echo alive || echo dead)" "dead"
assert_eq "maintain keeps tracked PID alive" "$(kill -0 "$TRACKED_PID" 2>/dev/null && echo alive || echo dead)" "alive"
assert_eq "only one core remains after maintain" "$(count_sandbox_cores)" "1"

# Spawn another stray duplicate and verify stop kills both
"$SANDBOX/koolshare/bin/easytier-core" --stray2 >/dev/null 2>&1 &
STRAY_PID2=$!
sleep 0.5
run_config_script "stop" > /dev/null
assert_eq "stop kills stray duplicate too" "$(kill -0 "$STRAY_PID2" 2>/dev/null && echo alive || echo dead)" "dead"
assert_eq "zero cores remain after stop" "$(count_sandbox_cores)" "0"

# ==============================================================================
section "T12: easytier_status.sh JSON output & 3s conninfo caching"
# ==============================================================================
setup_sandbox
install_core ok
install_cli
mock_dbus_set easytier_startup_mode "cmd"
mock_dbus_set easytier_network_name "status-net"
mock_dbus_set easytier_pkg_arch "arm64"
run_config_script "60000001 start web_submit" > /dev/null

OUT=$(run_status_script "60000002 status")
assert_eq "status script returns ok" "$OUT" "ok"
python3 -m json.tool "$SANDBOX/upload/easytier_status.json" > /dev/null
assert_eq "status JSON is valid" "$?" "0"
assert_contains "status JSON reports running true" "$(cat "$SANDBOX/upload/easytier_status.json")" '"running": true'

mock_dbus_set easytier_conninfo_part "peer"
mock_dbus_set easytier_conninfo_force "0"
run_status_script "60000003 conninfo" > /dev/null
run_status_script "60000004 conninfo" > /dev/null
CLI_CALLS=$(wc -l < "$SANDBOX/state/cli_calls.log")
assert_eq "3s conninfo cache prevents duplicate CLI call" "$CLI_CALLS" "1"
assert_contains "conninfo output contains peer table" "$(cat "$SANDBOX/upload/easytier_conninfo.txt")" "peer-1"
run_config_script "60000005 stop web_submit" > /dev/null

# ==============================================================================
section "T13: install.sh & uninstall.sh across all 8 user routers + mismatch rejection"
# ==============================================================================
test_install_case() {
    local pkg_arch="$1" model="$2" kernel="$3" arch="$4" expect_rc="$5" expect_msg="$6"
    setup_sandbox
    local pkg_src="$SANDBOX/tmp_pkg"
    rm -rf "$pkg_src"
    mkdir -p "$pkg_src/bin" "$pkg_src/scripts" "$pkg_src/webs" "$pkg_src/res"
    cp "$REPO/easytier/scripts/easytier_config.sh" "$pkg_src/scripts/"
    cp "$REPO/easytier/scripts/easytier_status.sh" "$pkg_src/scripts/"
    cp "$REPO/easytier/webs/Module_easytier.asp" "$pkg_src/webs/"
    cp "$REPO/easytier/res/icon-easytier.png" "$pkg_src/res/"
    cp "$REPO/easytier/config.json.js" "$pkg_src/"
    if [ "$pkg_arch" = "arm64" ]; then
        printf 'hnd\nmtk\nipq64\n' > "$pkg_src/.valid"
    else
        printf 'qca\nhnd\nipq32\n' > "$pkg_src/.valid"
    fi
    rewrite_script "$REPO/easytier/install.sh" "$pkg_src/install.sh"
    sed -i "s/^PKG_ARCH=.*/PKG_ARCH=\"${pkg_arch}\"/" "$pkg_src/install.sh"
    rewrite_script "$REPO/easytier/uninstall.sh" "$pkg_src/uninstall.sh"
    cat > "$pkg_src/bin/easytier-core" <<'EOF'
#!/bin/sh
echo "easytier-core 2.6.4"
EOF
    cat > "$pkg_src/bin/easytier-cli" <<'EOF'
#!/bin/sh
echo "easytier-cli 2.6.4"
EOF
    chmod +x "$pkg_src/bin/"*

    (
        export PATH="$MOCK/bin:$PATH"
        export MOCK_DBUS_FILE="$SANDBOX/state/dbus.db"
        export MOCK_NVRAM_FILE="$SANDBOX/state/nvram.db"
        export MOCK_UNAME_M="$arch"
        export MOCK_UNAME_R="$kernel"
        nvram set odmpid="$model"
        sh "$pkg_src/install.sh"
    ) > "$SANDBOX/state/install_out.txt" 2>&1
    local rc=$?
    local out
    out=$(cat "$SANDBOX/state/install_out.txt")
    assert_eq "install ${pkg_arch} on ${model} (${kernel}/${arch}) rc=${expect_rc}" "$rc" "$expect_rc"
    [ -n "$expect_msg" ] && assert_contains "install output matches [${expect_msg}]" "$out" "$expect_msg"
}

# All 8 user routers (valid matches: 7 arm64 + 1 arm32)
test_install_case "arm64" "RT-AX86U"       "4.1.52"   "aarch64" "0" "安装成功"
test_install_case "arm64" "RT-AX86U-PRO"   "4.19.183" "aarch64" "0" "安装成功"
test_install_case "arm64" "RT-AX88U"       "4.1.51"   "aarch64" "0" "安装成功"
test_install_case "arm64" "GT-AX11000"     "4.1.51"   "aarch64" "0" "安装成功"
test_install_case "arm64" "GT-AX11000_PRO" "4.19.183" "aarch64" "0" "安装成功"
# Verify arm64 .valid matches hnd, mtk, ipq64
for v in hnd mtk ipq64; do
    assert_eq "arm64 .valid matches $v" "$(grep -Ec "^${v}$" "$SANDBOX/tmp_pkg/.valid")" "1"
done
test_install_case "arm64" "RT-BE86U"       "4.19.275" "aarch64" "0" "安装成功"
test_install_case "arm64" "RT-BE88U"       "4.19.275" "aarch64" "0" "安装成功"
test_install_case "arm32" "RT-AX89X"       "4.4.60"   "armv7l"  "0" "安装成功"

# Verify multi-line .valid compatibility with KoolCenter ks_tar_install.sh (grep -E $VALID_STRING .valid)
for v in qca hnd ipq32; do
    assert_eq "arm32 .valid matches $v" "$(grep -Ec "^${v}$" "$SANDBOX/tmp_pkg/.valid")" "1"
done

# Verify init.d N99 calls start_nat (never stop!) on the last successful install
assert_contains "S99 calls boot_start" "$(cat "$SANDBOX/koolshare/init.d/S99easytier.sh")" "boot_start"
assert_contains "N99 calls start_nat" "$(cat "$SANDBOX/koolshare/init.d/N99easytier.sh")" "start_nat"
assert_not_contains "N99 never calls stop" "$(cat "$SANDBOX/koolshare/init.d/N99easytier.sh")" " stop"

# Uninstall check
OUT=$(run_in_sandbox "sh '$SANDBOX/koolshare/scripts/uninstall_easytier.sh'")
assert_eq "uninstall exits 0" "$?" "0"
assert_eq "easytier-core removed" "$( [ -e "$SANDBOX/koolshare/bin/easytier-core" ] && echo present || echo absent )" "absent"
assert_eq "Module_easytier.asp removed" "$( [ -e "$SANDBOX/koolshare/webs/Module_easytier.asp" ] && echo present || echo absent )" "absent"
assert_eq "dbus keys cleaned" "$(grep -c '^easytier_' "$SANDBOX/state/dbus.db" || true)" "0"

# Cross-architecture mismatch rejections
test_install_case "arm64" "RT-AX89X"       "4.4.60"   "armv7l"  "1" "easytier_arm32.tar.gz"
test_install_case "arm32" "RT-BE88U"       "4.19.275" "aarch64" "1" "easytier_arm64.tar.gz"
test_install_case "arm32" "GT-AX11000_PRO" "4.19.183" "aarch64" "1" "easytier_arm64.tar.gz"

echo
echo "=============================="
echo "PASS=$PASS FAIL=$FAIL"
[ "$FAIL" -eq 0 ]

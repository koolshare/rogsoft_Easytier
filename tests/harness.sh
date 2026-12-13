#!/bin/bash
# Isolated test harness for binbat/eastier-merlin

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SANDBOX="${ET_SANDBOX:-/tmp/et_harness}"
MOCK="$REPO/tests/mock"

PASS=0
FAIL=0

rewrite_script() {
    local src="$1"
    local dst="$2"
    sed -e "s#/koolshare#${SANDBOX}/koolshare#g" \
        -e "s#/usr/bin/skipd#${SANDBOX}/usr/bin/skipd#g" \
        -e "s#/www/#${SANDBOX}/www/#g" \
        -e "s#/var/run/easytier.pid#${SANDBOX}/run/easytier.pid#g" \
        -e "s#/var/lock/easytier.lock#${SANDBOX}/lock/easytier.lock#g" \
        -e "s#/tmp/upload#${SANDBOX}/upload#g" \
        -e "s#/tmp/easytier_start_time#${SANDBOX}/state/easytier_start_time#g" \
        -e "s#/tmp/easytier_fw_state#${SANDBOX}/state/easytier_fw_state#g" \
        -e "s#/tmp/easytier_conninfo#${SANDBOX}/state/easytier_conninfo#g" \
        -e "s#/tmp/easytier_core.ver#${SANDBOX}/state/easytier_core.ver#g" \
        "$src" > "$dst"
    chmod +x "$dst"
}

setup_sandbox() {
    # Clean up any leftover background mock core process from prior runs
    if [ -f "$SANDBOX/run/easytier.pid" ]; then
        kill "$(cat "$SANDBOX/run/easytier.pid" 2>/dev/null)" 2>/dev/null || true
    fi
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX/koolshare/scripts" "$SANDBOX/koolshare/bin" \
        "$SANDBOX/koolshare/configs" "$SANDBOX/koolshare/webs" \
        "$SANDBOX/koolshare/res" "$SANDBOX/koolshare/init.d" \
        "$SANDBOX/usr/bin" "$SANDBOX/www/css" \
        "$SANDBOX/run" "$SANDBOX/lock" "$SANDBOX/upload" "$SANDBOX/state"

    cp "$MOCK/lib/base.sh" "$SANDBOX/koolshare/scripts/base.sh"
    chmod +x "$SANDBOX/koolshare/scripts/base.sh"

    printf '#!/bin/sh\nexit 0\n' > "$SANDBOX/koolshare/bin/httpdb"
    printf '#!/bin/sh\nexit 0\n' > "$SANDBOX/usr/bin/skipd"
    chmod +x "$SANDBOX/koolshare/bin/httpdb" "$SANDBOX/usr/bin/skipd"
    printf '.tab_NW:hover{ background: #4F5B5F; }\n' > "$SANDBOX/www/form_style.css"

    rewrite_script "$REPO/easytier/scripts/easytier_config.sh" "$SANDBOX/koolshare/scripts/easytier_config.sh"
    rewrite_script "$REPO/easytier/scripts/easytier_status.sh" "$SANDBOX/koolshare/scripts/easytier_status.sh"

    export MOCK_DBUS_FILE="$SANDBOX/state/dbus.db"
    export MOCK_NVRAM_FILE="$SANDBOX/state/nvram.db"
    export MOCK_IPT_STATE="$SANDBOX/state/ipt.state"
    export MOCK_IPT_LOG="$SANDBOX/state/ipt.log"
    export MOCK_CRU_FILE="$SANDBOX/state/cru.db"
    export MOCK_SYSCTL_LOG="$SANDBOX/state/sysctl.log"
    : > "$MOCK_DBUS_FILE"
    : > "$MOCK_NVRAM_FILE"
    : > "$MOCK_IPT_STATE"
    : > "$MOCK_IPT_LOG"
    : > "$MOCK_CRU_FILE"
}

install_core() {
    local mode="$1"
    case "$mode" in
        ok)
            cat > "$SANDBOX/koolshare/bin/easytier-core" <<EOF
#!/bin/sh
for arg in "\$@"; do
    case "\$arg" in
        -V|--version)
            echo "easytier-core 2.6.4"
            exit 0
            ;;
        --help|-h)
            echo "easytier-core --check-config"
            exit 0
            ;;
        --check-config)
            if grep -q "INVALID_CONFIG" "\$3" 2>/dev/null; then
                echo "parse error: INVALID_CONFIG" >&2
                exit 1
            fi
            exit 0
            ;;
    esac
done
: > "${SANDBOX}/state/core_argv.txt"
for a in "\$@"; do
    printf '%s\n' "\$a" >> "${SANDBOX}/state/core_argv.txt"
done
printf '%s' "\${ET_VPN_PORTAL_PRIVATE_KEY:-}" > "${SANDBOX}/state/core_env_key.txt"
if [ -e "/proc/\$\$/fd/9" ]; then
    echo "OPEN" > "${SANDBOX}/state/core_fd9.txt"
else
    echo "CLOSED" > "${SANDBOX}/state/core_fd9.txt"
fi
exec sleep 60
EOF
            ;;
        fail)
            cat > "$SANDBOX/koolshare/bin/easytier-core" <<'EOF'
#!/bin/sh
case "$1" in
    -V|--version) echo "easytier-core 2.6.4"; exit 0 ;;
    --help|-h) echo "easytier-core"; exit 0 ;;
esac
echo "core: fatal config error" >&2
exit 1
EOF
            ;;
        missing)
            rm -f "$SANDBOX/koolshare/bin/easytier-core"
            ;;
    esac
    [ -f "$SANDBOX/koolshare/bin/easytier-core" ] && chmod +x "$SANDBOX/koolshare/bin/easytier-core"
}

install_cli() {
    cat > "$SANDBOX/koolshare/bin/easytier-cli" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "${SANDBOX}/state/cli_calls.log"
echo "| ipv4 | hostname | cost | lat(ms) |"
echo "| 10.126.126.2 | peer-1 | Local | 1.2 |"
EOF
    chmod +x "$SANDBOX/koolshare/bin/easytier-cli"
}

run_in_sandbox() {
    local cmd="$1"
    (
        export PATH="$MOCK/bin:$PATH"
        export MOCK_DBUS_FILE="$SANDBOX/state/dbus.db"
        export MOCK_NVRAM_FILE="$SANDBOX/state/nvram.db"
        export MOCK_IPT_STATE="$SANDBOX/state/ipt.state"
        export MOCK_IPT_LOG="$SANDBOX/state/ipt.log"
        export MOCK_CRU_FILE="$SANDBOX/state/cru.db"
        export MOCK_SYSCTL_LOG="$SANDBOX/state/sysctl.log"
        cd "$SANDBOX" || exit 1
        sh -c "$cmd" 2>&1
    )
}

run_config_script() {
    local argv="$1"
    run_in_sandbox "sh '$SANDBOX/koolshare/scripts/easytier_config.sh' $argv"
}

run_status_script() {
    local argv="$1"
    run_in_sandbox "sh '$SANDBOX/koolshare/scripts/easytier_status.sh' $argv"
}

mock_dbus_set() {
    PATH="$MOCK/bin:$PATH" MOCK_DBUS_FILE="$SANDBOX/state/dbus.db" dbus set "$1" "$2"
}

mock_dbus_get() {
    PATH="$MOCK/bin:$PATH" MOCK_DBUS_FILE="$SANDBOX/state/dbus.db" dbus get "$1"
}

assert_eq() {
    local desc="$1" actual="$2" expected="$3"
    if [ "$actual" = "$expected" ]; then
        PASS=$((PASS + 1)); echo "  ok: $desc"
    else
        FAIL=$((FAIL + 1))
        echo "  FAIL: $desc"
        echo "    expected: [$expected]"
        echo "    actual:   [$actual]"
    fi
}

assert_contains() {
    local desc="$1" haystack="$2" needle="$3"
    case "$haystack" in
        *"$needle"*) PASS=$((PASS + 1)); echo "  ok: $desc" ;;
        *)
            FAIL=$((FAIL + 1))
            echo "  FAIL: $desc"
            echo "    expected to contain: [$needle]"
            echo "    haystack: $(printf '%s' "$haystack" | head -c 500)"
            ;;
    esac
}

assert_not_contains() {
    local desc="$1" haystack="$2" needle="$3"
    case "$haystack" in
        *"$needle"*)
            FAIL=$((FAIL + 1))
            echo "  FAIL: $desc"
            echo "    must NOT contain: [$needle]"
            echo "    haystack: $(printf '%s' "$haystack" | head -c 500)"
            ;;
        *) PASS=$((PASS + 1)); echo "  ok: $desc" ;;
    esac
}

section() { echo; echo "## $1"; }

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="/res/icon-easytier.png" />
<link rel="icon" href="/res/icon-easytier.png" />
<title>软件中心 - EasyTier</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="/device-map/device-map.css" />
<link rel="stylesheet" type="text/css" href="/js/table/table.css" />
<link rel="stylesheet" type="text/css" href="/res/layer/theme/default/layer.css" />
<link rel="stylesheet" type="text/css" href="/res/softcenter.css" />
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/popup.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<script language="JavaScript" type="text/javascript" src="/js/httpApi.js"></script>
<script language="JavaScript" type="text/javascript" src="/client_function.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/js/table/table.js"></script>
<script language="JavaScript" type="text/javascript" src="/res/softcenter.js"></script>
<script language="JavaScript" type="text/javascript" src="/validator.js"></script>
<style type="text/css">
a:focus { outline: none; }
.SimpleNote { padding: 5px 5px; line-height: 1.7; }
i { color: #FC0; font-style: normal; }
.loadingBarBlock { width: 740px; }
.popup_bar_bg_ks {
	position: fixed;
	margin: auto;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	z-index: 99;
	filter: alpha(opacity=90);
	visibility: hidden;
	overflow: hidden;
	background: rgba(68, 79, 83, 0.85);
}
.FormTitle em { color: #00ffe4; font-style: normal; }
.FormTable th { width: 26%; }
.formfonttitle { font-family: Roboto-Light, "Microsoft JhengHei"; font-size: 18px; margin-left: 5px; }
.FormTitle, .FormTable, .FormTable th, .FormTable td, .FormTable thead td {
	font-size: 13px;
	font-family: Roboto-Light, "Microsoft JhengHei";
}
.et_tabs {
	display: flex;
	flex-wrap: wrap;
	gap: 6px;
	margin: 10px 5px;
	border-bottom: 1px solid #6b8fa3;
	padding-bottom: 8px;
}
.et_tab_btn {
	padding: 6px 14px;
	cursor: pointer;
	border: 1px solid #6b8fa3;
	border-radius: 4px;
	background: rgba(0, 0, 0, 0.25);
	color: #dcdcdc;
	font-size: 13px;
}
.et_tab_btn.active {
	background: #2b7a78;
	border-color: #00ffe4;
	color: #ffffff;
	font-weight: bold;
}
.et_subtabs {
	display: flex;
	flex-wrap: wrap;
	gap: 4px;
	margin: 8px 0;
}
.et_subtab_btn {
	padding: 4px 10px;
	cursor: pointer;
	border: 1px solid #557080;
	border-radius: 3px;
	background: rgba(0, 0, 0, 0.2);
	color: #cccccc;
	font-size: 12px;
}
.et_subtab_btn.active {
	background: #1f5f78;
	border-color: #00ffe4;
	color: #ffffff;
}
.et_badge_run {
	display: inline-block;
	padding: 2px 8px;
	border-radius: 3px;
	background: #2e8b57;
	color: #fff;
	font-weight: bold;
}
.et_badge_stop {
	display: inline-block;
	padding: 2px 8px;
	border-radius: 3px;
	background: #666;
	color: #fff;
}
.et_badge_err {
	display: inline-block;
	padding: 2px 8px;
	border-radius: 3px;
	background: #c0392b;
	color: #fff;
	font-weight: bold;
}
.et_cli_box {
	background: rgba(0, 0, 0, 0.35);
	border: 1px solid #557080;
	border-radius: 4px;
	padding: 8px;
	width: 100%;
	max-width: 100%;
	box-sizing: border-box;
	overflow-x: auto;
	overflow-y: auto;
	max-height: 440px;
}
.et_cli_table {
	width: 100%;
	border-collapse: collapse;
	font-size: 12px;
}
.et_cli_table th, .et_cli_table td {
	border: 1px solid #4e6675;
	padding: 5px 8px;
	text-align: left;
	white-space: nowrap;
}
.et_cli_table th {
	background: #1f2b30;
	color: #00ffe4;
	position: sticky;
	top: 0;
	z-index: 1;
}
.et_cli_table.et_cli_table_wrap {
	table-layout: fixed;
	width: 100%;
}
.et_cli_table.et_cli_table_wrap th,
.et_cli_table.et_cli_table_wrap td {
	white-space: normal;
	word-break: break-word;
	overflow-wrap: anywhere;
	vertical-align: top;
}
.et_pre {
	margin: 0;
	white-space: pre-wrap;
	word-break: break-all;
	font-family: "Courier New", Consolas, monospace;
	font-size: 12px;
	color: #e6e6e6;
	line-height: 1.45;
}
.et_textarea {
	width: 98%;
	height: auto !important;
	min-height: 54px;
	padding: 6px 8px;
	box-sizing: border-box;
	font-family: "Courier New", Consolas, monospace;
	font-size: 12px;
	line-height: 1.45;
	resize: vertical;
}
.et_textarea_toml {
	width: 100%;
	min-height: 400px;
}
.et_textarea_log {
	width: 100%;
	min-height: 360px;
}
.et_hint {
	color: #FC0;
	font-size: 12px;
	margin-top: 3px;
	line-height: 1.4;
}
</style>
<script type="text/javascript">
var PKG_NAME="easytier";
var PKG_ARCH="arm64";
var PKG_VERSION="2.6.4-2";

var dbus = {};
var count_down = -1;
var refresh_flag = 0;
var current_tab = "status";
var current_conn_part = "node";
var current_log_type = "plugin";
var log_auto_timer = null;

var TEXT_FIELDS = [
	"easytier_startup_mode",
	"easytier_network_name",
	"easytier_network_secret",
	"easytier_ipv4",
	"easytier_ipv6",
	"easytier_hostname",
	"easytier_instance_name",
	"easytier_peers",
	"easytier_proxy_networks",
	"easytier_listener_mode",
	"easytier_tcp_port",
	"easytier_ws_port",
	"easytier_wss_port",
	"easytier_wg_port",
	"easytier_quic_port",
	"easytier_rpc_portal",
	"easytier_log_level",
	"easytier_web_config",
	"easytier_web_uuid",
	"easytier_tunname",
	"easytier_mtu",
	"easytier_default_protocol",
	"easytier_encryption_algorithm",
	"easytier_compression",
	"easytier_multi_thread_count",
	"easytier_socks_port",
	"easytier_manual_routes",
	"easytier_exit_nodes",
	"easytier_mapped_listeners",
	"easytier_port_forward",
	"easytier_whitelist",
	"easytier_rpc_portal_whitelist",
	"easytier_udp_white_port",
	"easytier_tcp_white_port",
	"easytier_stun_servers",
	"easytier_tcp_stun_servers",
	"easytier_tld_dns_zone",
	"easytier_foreign_relay_bps_limit",
	"easytier_instance_recv_bps_limit",
	"easytier_vpn_portal",
	"easytier_vpn_portal_clients",
	"easytier_vpn_portal_private_key",
	"easytier_extra_args",
	"easytier_check_ips",
	"easytier_check_interval"
];

var CHECK_FIELDS = [
	"easytier_autostart",
	"easytier_ip_dhcp",
	"easytier_no_tun",
	"easytier_smoltcp",
	"easytier_proxy_forward",
	"easytier_disable_ipv6",
	"easytier_latency_first",
	"easytier_exit_node",
	"easytier_disable_encryption",
	"easytier_multi_thread",
	"easytier_disable_p2p",
	"easytier_p2p_only",
	"easytier_lazy_p2p",
	"easytier_need_p2p",
	"easytier_disable_udp",
	"easytier_disable_tcp",
	"easytier_disable_sym",
	"easytier_kcp_proxy",
	"easytier_kcp_input",
	"easytier_quic_proxy",
	"easytier_quic_input",
	"easytier_disable_relay_kcp",
	"easytier_relay_kcp",
	"easytier_disable_relay_quic",
	"easytier_relay_quic",
	"easytier_bind_device",
	"easytier_private_mode",
	"easytier_relay_all",
	"easytier_relay_network",
	"easytier_accept_dns",
	"easytier_disable_upnp",
	"easytier_auto_firewall",
	"easytier_fw_tun_input",
	"easytier_fw_et_to_lan",
	"easytier_fw_lan_to_et",
	"easytier_fw_et_to_wan",
	"easytier_fw_masq",
	"easytier_fw_wan_ports",
	"easytier_check_enable"
];

var LIST_TEXTAREAS = {
	"easytier_peers": true,
	"easytier_proxy_networks": true,
	"easytier_manual_routes": true,
	"easytier_exit_nodes": true,
	"easytier_mapped_listeners": true,
	"easytier_port_forward": true,
	"easytier_whitelist": true,
	"easytier_stun_servers": true,
	"easytier_tcp_stun_servers": true,
	"easytier_vpn_portal_clients": true,
	"easytier_check_ips": true
};

function escapeHtml(str) {
	if (str === null || str === undefined) return "";
	return String(str)
		.replace(/&/g, "&amp;")
		.replace(/</g, "&lt;")
		.replace(/>/g, "&gt;")
		.replace(/"/g, "&quot;")
		.replace(/'/g, "&#39;");
}

function encodeBase64Utf8(str) {
	return btoa(unescape(encodeURIComponent(str)));
}

function decodeBase64Utf8(b64) {
	return decodeURIComponent(escape(atob(b64)));
}

function formatBytes(n) {
	var v = parseFloat(n || 0);
	if (isNaN(v) || v <= 0) return "0 B";
	var units = ["B", "KB", "MB", "GB", "TB"];
	var i = 0;
	while (v >= 1024 && i < units.length - 1) {
		v = v / 1024;
		i++;
	}
	return v.toFixed(i === 0 ? 0 : 2) + " " + units[i];
}

function menu_hook(title, tab) {
	tabtitle[tabtitle.length - 1] = new Array("", "easytier");
	tablink[tablink.length - 1] = new Array("", "Module_easytier.asp");
}

function init() {
	show_menu(menu_hook);
	register_event();
	E("easytier_version_lbl").innerHTML = "v" + PKG_VERSION + " (" + PKG_ARCH + ")";
	get_dbus_data();
	switch_tab("status");
	refresh_status_loop();
}

function register_event() {
	$(".popup_bar_bg_ks").click(function() {
		count_down = -1;
	});
	$(window).resize(function() {
		if ($(".popup_bar_bg_ks").css("visibility") === "visible") {
			centerLoadingBar();
		}
	});
}

function centerLoadingBar() {
	document.scrollingElement.scrollTop = 0;
	var page_h = window.innerHeight || document.documentElement.clientHeight || document.body.clientHeight;
	var page_w = window.innerWidth || document.documentElement.clientWidth || document.body.clientWidth;
	var log_h = E("loadingBarBlock").clientHeight;
	var log_w = E("loadingBarBlock").clientWidth;
	var log_h_offset = (page_h - log_h) / 2;
	var log_w_offset = (page_w - log_w) / 2 + 90;
	$("#loadingBarBlock").offset({top: log_h_offset, left: log_w_offset});
}

function get_dbus_data() {
	$.ajax({
		type: "GET",
		url: "/_api/easytier_",
		dataType: "json",
		async: false,
		success: function(data) {
			dbus = (data && data.result && data.result[0]) ? data.result[0] : {};
			conf2obj();
		},
		error: function() {
			dbus = {};
			conf2obj();
		}
	});
}

function conf2obj() {
	var i, id, val;
	for (i = 0; i < TEXT_FIELDS.length; i++) {
		id = TEXT_FIELDS[i];
		if (!E(id)) continue;
		val = dbus[id];
		if (val !== undefined && val !== null) {
			if (LIST_TEXTAREAS[id]) {
				E(id).value = String(val).replace(/,/g, "\n");
			} else {
				E(id).value = val;
			}
		}
	}
	for (i = 0; i < CHECK_FIELDS.length; i++) {
		id = CHECK_FIELDS[i];
		if (!E(id)) continue;
		if (dbus[id] !== undefined) {
			E(id).checked = (dbus[id] === "1");
		}
	}
	if (dbus["easytier_config_content_encoded"]) {
		try {
			E("easytier_config_content").value = decodeBase64Utf8(dbus["easytier_config_content_encoded"]);
		} catch (e) {
			if (dbus["easytier_config_content"]) {
				E("easytier_config_content").value = dbus["easytier_config_content"];
			}
		}
	}
	if (dbus["easytier_version"]) {
		E("easytier_version_lbl").innerHTML = "v" + dbus["easytier_version"] + " (" + (dbus["easytier_pkg_arch"] || PKG_ARCH) + ")";
	}
	update_mode_visibility();
}

function update_mode_visibility() {
	var mode = E("easytier_startup_mode").value || "cmd";
	var listenerMode = E("easytier_listener_mode").value || "ON";
	var showCmd = (mode === "cmd");
	var showCfg = (mode === "config");
	var showWeb = (mode === "web");
	var showPorts = (showCmd && listenerMode === "ON") || showWeb;

	$(".mode_cmd").css("display", showCmd ? "" : "none");
	$(".mode_cmd_web").css("display", (showCmd || showWeb) ? "" : "none");
	$(".mode_config").css("display", showCfg ? "" : "none");
	$(".mode_web").css("display", showWeb ? "" : "none");
	$(".mode_ports").css("display", showPorts ? "" : "none");
}

function toggle_cmd_advanced() {
	var body = E("cmd_advanced_body");
	var btn = E("btn_toggle_cmd_adv");
	var show = (body.style.display === "none");
	body.style.display = show ? "" : "none";
	btn.innerHTML = show
		? "▾ 收起高级命令行参数（MTU / 路由 / 打洞 / 加密 / 门户 / 额外参数）"
		: "▸ 展开高级命令行参数（MTU / 路由 / 打洞 / 加密 / 门户 / 额外参数）";
}

function switch_tab(tabName) {
	current_tab = tabName;
	var tabs = ["status", "config", "advanced", "logs"];
	var i;
	for (i = 0; i < tabs.length; i++) {
		var t = tabs[i];
		E("panel_" + t).style.display = (t === tabName) ? "" : "none";
		E("tab_btn_" + t).className = (t === tabName) ? "et_tab_btn active" : "et_tab_btn";
	}
	if (tabName === "status") {
		fetch_status_detail();
		load_conninfo(current_conn_part, false);
	} else if (tabName === "logs") {
		refresh_log_view();
	}
}

function collect_fields() {
	var fields = {};
	var i, id, raw;
	for (i = 0; i < TEXT_FIELDS.length; i++) {
		id = TEXT_FIELDS[i];
		if (!E(id)) continue;
		raw = E(id).value;
		if (LIST_TEXTAREAS[id]) {
			var lines = raw.replace(/\r/g, "").split("\n");
			var cleaned = [];
			var j;
			for (j = 0; j < lines.length; j++) {
				var item = $.trim(lines[j]);
				if (item) cleaned.push(item);
			}
			fields[id] = cleaned.join(",");
		} else {
			fields[id] = $.trim(raw);
		}
	}
	for (i = 0; i < CHECK_FIELDS.length; i++) {
		id = CHECK_FIELDS[i];
		if (!E(id)) continue;
		fields[id] = E(id).checked ? "1" : "0";
	}

	var mode = fields["easytier_startup_mode"] || "cmd";
	if (mode === "config") {
		var tomlText = E("easytier_config_content").value;
		fields["easytier_config_content_encoded"] = tomlText ? encodeBase64Utf8(tomlText) : "";
		fields["easytier_config_content"] = "";
	}
	return fields;
}

function validate_before_submit(action, fields) {
	if (action === "stop" || action === "save_autostart" || action === "clear_runtime_log") {
		return true;
	}
	var mode = fields["easytier_startup_mode"] || "cmd";
	if (mode === "config") {
		if (!$.trim(E("easytier_config_content").value)) {
			alert("配置文件内容不能为空！");
			return false;
		}
	} else if (mode === "web") {
		if (!fields["easytier_web_config"]) {
			alert("请填写 Web 控制台服务器地址！");
			return false;
		}
	} else {
		if (!fields["easytier_network_name"]) {
			alert("请填写网络名称 (network_name)！");
			return false;
		}
	}
	return true;
}

function submit_action(action) {
	var fields = collect_fields();
	if (!validate_before_submit(action, fields)) {
		return false;
	}
	var id = parseInt(Math.random() * 100000000, 10);
	var postData = {
		"id": id,
		"method": "easytier_config.sh",
		"params": [action, "web_submit"],
		"fields": fields
	};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		timeout: 20000,
		success: function() {
			get_log(0);
		},
		error: function() {
			alert("请求发送失败或超时，请稍后在运行日志查看结果。");
		}
	});
}

function save_autostart_quick() {
	var val = E("easytier_autostart").checked ? "1" : "0";
	var id = parseInt(Math.random() * 100000000, 10);
	var postData = {
		"id": id,
		"method": "easytier_config.sh",
		"params": ["save_autostart", "web_submit"],
		"fields": {"easytier_autostart": val}
	};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		timeout: 10000,
		success: function() {
			get_log(0);
		},
		error: function() {
			alert("保存自启动设置失败！");
		}
	});
}

function refresh_status_loop() {
	var id = parseInt(Math.random() * 100000000, 10);
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify({"id": id, "method": "easytier_config.sh", "params": ["status"], "fields": {}}),
		dataType: "json",
		timeout: 5000,
		success: function(resp) {
			var stateText = (resp && resp.result) ? resp.result : "停止";
			render_basic_state(stateText);
			if (current_tab === "status") {
				fetch_status_detail();
			}
			setTimeout(refresh_status_loop, 10000);
		},
		error: function() {
			render_basic_state("停止");
			setTimeout(refresh_status_loop, 8000);
		}
	});
}

function render_basic_state(stateText) {
	var badgeClass = "et_badge_stop";
	if (stateText === "运行") badgeClass = "et_badge_run";
	else if (stateText === "异常") badgeClass = "et_badge_err";
	E("st_badge").innerHTML = "<span class='" + badgeClass + "'>" + escapeHtml(stateText) + "</span>";
	var isRun = (stateText === "运行");
	E("btn_start").style.display = isRun ? "none" : "";
	E("btn_stop").style.display = isRun ? "" : "none";
	E("btn_restart").style.display = isRun ? "" : "none";
}

function fetch_status_detail() {
	var id = parseInt(Math.random() * 100000000, 10);
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify({"id": id, "method": "easytier_status.sh", "params": ["status"], "fields": {}}),
		dataType: "json",
		timeout: 6000,
		success: function() {
			$.ajax({
				url: "/_temp/easytier_status.json",
				type: "GET",
				cache: false,
				dataType: "json",
				success: function(st) {
					if (!st) return;
					E("st_pid").innerHTML = escapeHtml(st.pid || "-");
					E("st_uptime").innerHTML = escapeHtml(st.uptime || "-");
					E("st_ram").innerHTML = escapeHtml(st.ram || "-");
					E("st_core_ver").innerHTML = escapeHtml(st.core_version || "-");
					E("st_pkg_ver").innerHTML = escapeHtml((st.pkg_version || "-") + " / " + (st.pkg_arch || "-"));
					E("st_model").innerHTML = escapeHtml(st.model || "-");
					E("st_mode").innerHTML = escapeHtml(st.startup_mode || "-");
					if (st.tun && st.tun.exists) {
						E("st_tun").innerHTML = escapeHtml(
							(st.tun.name || "tun0") + " | IP: " + (st.tun.ip || "-") +
							" | MTU: " + (st.tun.mtu || "-") +
							" | RX: " + formatBytes(st.tun.rx_bytes) +
							" / TX: " + formatBytes(st.tun.tx_bytes)
						);
					} else {
						E("st_tun").innerHTML = "未创建 (--no-tun 或未启动)";
					}
				}
			});
		}
	});
}

function switch_conn_part(part) {
	current_conn_part = part;
	$(".et_subtab_btn").removeClass("active");
	E("subtab_" + part).className = "et_subtab_btn active";
	load_conninfo(part, false);
}

function load_conninfo(part, forceRefresh) {
	E("conninfo_box").innerHTML = "<div class='et_pre'>正在查询 " + escapeHtml(part) + " ...</div>";
	var id = parseInt(Math.random() * 100000000, 10);
	var fields = {
		"easytier_conninfo_part": part,
		"easytier_conninfo_force": forceRefresh ? "1" : "0"
	};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify({"id": id, "method": "easytier_status.sh", "params": ["conninfo"], "fields": fields}),
		dataType: "json",
		timeout: 10000,
		success: function() {
			$.ajax({
				url: "/_temp/easytier_conninfo.txt",
				type: "GET",
				cache: false,
				dataType: "text",
				success: function(txt) {
					render_cli_output(txt || "(无输出)");
				},
				error: function() {
					E("conninfo_box").innerHTML = "<div class='et_pre'>无法读取诊断输出。</div>";
				}
			});
		},
		error: function() {
			E("conninfo_box").innerHTML = "<div class='et_pre'>查询诊断信息请求失败。</div>";
		}
	});
}

function render_cli_output(text) {
	var lines = text.replace(/\r/g, "").split("\n");
	var rows = [];
	var i;
	for (i = 0; i < lines.length; i++) {
		var line = $.trim(lines[i]);
		if (line.indexOf("|") === 0 && line.lastIndexOf("|") === line.length - 1 && line.length > 2) {
			var inner = line.slice(1, -1);
			// Skip markdown/ASCII separator rows like |---|---| or |---+---+---|
			if (/^[\s\-+|:=]+$/.test(inner)) {
				continue;
			}
			var cells = inner.split("|");
			var parsed = [];
			var c;
			for (c = 0; c < cells.length; c++) {
				parsed.push($.trim(cells[c]));
			}
			rows.push(parsed);
		}
	}
	if (rows.length >= 2) {
		var isStats = (current_conn_part === "stats") || (rows[0].length === 3 && rows[0][2] === "Labels");
		var html = isStats
			? "<table class='et_cli_table et_cli_table_wrap'><colgroup><col style='width:34%' /><col style='width:14%' /><col style='width:52%' /></colgroup><thead><tr>"
			: "<table class='et_cli_table'><thead><tr>";
		var col;
		for (col = 0; col < rows[0].length; col++) {
			html += "<th>" + escapeHtml(rows[0][col]) + "</th>";
		}
		html += "</tr></thead><tbody>";
		var r;
		for (r = 1; r < rows.length; r++) {
			html += "<tr>";
			for (col = 0; col < rows[r].length; col++) {
				html += "<td>" + escapeHtml(rows[r][col]) + "</td>";
			}
			html += "</tr>";
		}
		html += "</tbody></table>";
		E("conninfo_box").innerHTML = html;
	} else {
		E("conninfo_box").innerHTML = "<pre class='et_pre'>" + escapeHtml(text) + "</pre>";
	}
}

function insert_toml_template() {
	var tpl = [
		'hostname = "asus-router"',
		'instance_name = "default"',
		'dhcp = false',
		'ipv4 = "10.126.126.1/24"',
		'rpc_portal = "127.0.0.1:15888"',
		'listeners = [',
		'    "tcp://0.0.0.0:11010",',
		'    "udp://0.0.0.0:11010",',
		']',
		'',
		'[network_identity]',
		'network_name = "my-network"',
		'network_secret = "change-me-strong-secret"',
		'',
		'[[peer]]',
		'uri = "tcp://public.easytier.cn:11010"',
		'',
		'[[proxy_network]]',
		'cidr = "192.168.50.0/24"',
		'',
		'[flags]',
		'no_tun = false'
	].join("\n");
	if ($.trim(E("easytier_config_content").value) !== "" && !confirm("确定要用推荐模板覆盖当前配置内容吗？")) {
		return;
	}
	E("easytier_config_content").value = tpl;
}

function clear_toml_config() {
	if (confirm("确定要清空 TOML 配置文件内容吗？")) {
		E("easytier_config_content").value = "";
	}
}

function toggle_secret_visibility(inputId, btn) {
	var el = E(inputId);
	if (!el) return;
	if (el.type === "password") {
		el.type = "text";
		btn.value = "隐藏";
	} else {
		el.type = "password";
		btn.value = "显示";
	}
}

function switch_log_type(typeName) {
	current_log_type = typeName;
	E("log_tab_plugin").className = (typeName === "plugin") ? "et_subtab_btn active" : "et_subtab_btn";
	E("log_tab_runtime").className = (typeName === "runtime") ? "et_subtab_btn active" : "et_subtab_btn";
	refresh_log_view();
}

function refresh_log_view() {
	if (current_log_type === "plugin") {
		$.ajax({
			url: "/_temp/easytier_log.txt",
			type: "GET",
			cache: false,
			dataType: "text",
			success: function(txt) {
				var box = E("inline_log_area");
				box.value = (txt || "暂无插件操作日志。").replace(/XU6J03M6/g, "");
				box.scrollTop = box.scrollHeight;
			},
			error: function() {
				E("inline_log_area").value = "暂无插件操作日志。";
			}
		});
	} else {
		var id = parseInt(Math.random() * 100000000, 10);
		$.ajax({
			type: "POST",
			url: "/_api/",
			data: JSON.stringify({"id": id, "method": "easytier_status.sh", "params": ["runtime_log"], "fields": {}}),
			dataType: "json",
			timeout: 6000,
			success: function() {
				$.ajax({
					url: "/_temp/easytier_runtime_view.txt",
					type: "GET",
					cache: false,
					dataType: "text",
					success: function(txt) {
						var box = E("inline_log_area");
						box.value = txt || "暂无核心运行日志。";
						box.scrollTop = box.scrollHeight;
					}
				});
			}
		});
	}
}

function toggle_log_autorefresh() {
	if (log_auto_timer) {
		clearInterval(log_auto_timer);
		log_auto_timer = null;
	}
	if (E("log_autorefresh_chk").checked) {
		log_auto_timer = setInterval(function() {
			if (current_tab === "logs") {
				refresh_log_view();
			}
		}, 4000);
	}
}

function get_log(viewOnly) {
	E("ok_button").style.visibility = "hidden";
	showWBLoadingBar();
	$.ajax({
		url: "/_temp/easytier_log.txt",
		type: "GET",
		cache: false,
		dataType: "text",
		success: function(response) {
			var retArea = E("log_content");
			retArea.value = response.replace(/XU6J03M6/g, " ");
			retArea.scrollTop = retArea.scrollHeight;
			if (viewOnly === 1 || response.indexOf("XU6J03M6") !== -1) {
				E("ok_button").style.visibility = "visible";
				if (viewOnly === 1) {
					count_down = -1;
					refresh_flag = 0;
				} else {
					count_down = 5;
					refresh_flag = 1;
				}
				count_down_close();
				setTimeout(function() {
					get_dbus_data();
					if (current_tab === "status") {
						fetch_status_detail();
					}
				}, 800);
				return;
			}
			setTimeout(function() { get_log(0); }, 350);
		},
		error: function() {
			E("loading_block_title").innerHTML = "&nbsp;&nbsp;暂无日志信息";
			E("log_content").value = "日志文件尚未生成或为空。";
			E("ok_button").style.visibility = "visible";
			count_down = -1;
			count_down_close();
		}
	});
}

function showWBLoadingBar() {
	E("loading_block_title").innerHTML = "&nbsp;&nbsp;EasyTier 日志信息";
	E("LoadingBar").style.visibility = "visible";
	centerLoadingBar();
}

function hideWBLoadingBar() {
	E("LoadingBar").style.visibility = "hidden";
	E("ok_button").style.visibility = "hidden";
	if (refresh_flag === 1) {
		refresh_flag = 0;
		refreshpage();
	}
}

function count_down_close() {
	if (count_down === 0) {
		hideWBLoadingBar();
		return;
	}
	if (count_down < 0) {
		E("ok_button1").value = "手动关闭";
		return;
	}
	E("ok_button1").value = "自动关闭（" + count_down + "）";
	count_down--;
	setTimeout(count_down_close, 1000);
}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
	<div id="TopBanner"></div>
	<div id="Loading" class="popup_bg"></div>
	<div id="LoadingBar" class="popup_bar_bg_ks" style="z-index: 201;">
		<table cellpadding="5" cellspacing="0" id="loadingBarBlock" class="loadingBarBlock" align="center">
			<tr>
				<td height="100">
					<div id="loading_block_title" style="margin:10px auto;margin-left:10px;width:85%; font-size:12pt;"></div>
					<div id="loading_block_spilt" style="margin:10px 0 10px 5px;" class="loading_block_spilt">
						<li><font color="#ffcc00">请等待操作日志输出完毕！</font></li>
					</div>
					<div style="margin-left:15px;margin-right:15px;margin-top:10px;outline: 1px solid #3c3c3c;overflow:hidden">
						<textarea cols="50" rows="24" wrap="off" readonly="readonly" id="log_content" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false" style="border:1px solid #000;width:99%; font-family:'Lucida Console'; font-size:11px;background:transparent;color:#FFFFFF;outline: none;padding-left:5px;padding-right:22px;overflow-x:hidden"></textarea>
					</div>
					<div id="ok_button" class="apply_gen" style="background:#000;visibility:hidden;">
						<input id="ok_button1" class="button_gen" type="button" onclick="hideWBLoadingBar()" value="确定" />
					</div>
				</td>
			</tr>
		</table>
	</div>
	<iframe name="hidden_frame" id="hidden_frame" width="0" height="0" frameborder="0"></iframe>
	<table class="content" align="center" cellpadding="0" cellspacing="0">
		<tr>
			<td width="17">&nbsp;</td>
			<td valign="top" width="202">
				<div id="mainMenu"></div>
				<div id="subMenu"></div>
			</td>
			<td valign="top">
				<div id="tabMenu" class="submenuBlock"></div>
				<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
					<tr>
						<td align="left" valign="top">
							<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle" style="table-layout:fixed;">
								<tr>
									<td bgcolor="#4D595D" colspan="3" valign="top">
										<div>&nbsp;</div>
										<div class="formfonttitle">EasyTier <label id="easytier_version_lbl" style="font-size:13px;color:#00ffe4;"></label></div>
										<div style="float: right; width: 15px; height: 25px; margin-top: -20px">
											<img id="return_btn" alt="返回软件中心" onclick="reload_Soft_Center();" align="right" style="cursor: pointer; position: absolute; margin-left: -30px; margin-top: -25px;" title="返回软件中心" src="/images/backprev.png" onmouseover="this.src='/images/backprevclick.png'" onmouseout="this.src='/images/backprev.png'" />
										</div>
										<div style="margin: 10px 0 10px 5px;" class="splitLine"></div>
										<div class="SimpleNote">
											<a href="https://github.com/EasyTier/EasyTier" target="_blank"><em>EasyTier</em></a> 是一个简单、安全、去中心化的异地组网与内网穿透 VPN 方案，支持命令行、TOML 配置与 Web 控制台三种启动方式。
											<br />
											<a href="https://easytier.cn/" target="_blank" class="ks_btn" style="margin-left:5px;">官方文档</a>
											<a href="https://easytier.cn/assistant/" target="_blank" class="ks_btn" style="margin-left:5px;">配置生成器</a>
											<a href="https://info.qtet.cn/uptime/easytier" target="_blank" class="ks_btn" style="margin-left:5px;">公共节点状态</a>
											<a href="javascript:void(0);" onclick="get_log(1);" class="ks_btn" style="margin-left:5px;">操作日志</a>
										</div>

										<div class="et_tabs">
											<button type="button" id="tab_btn_status" class="et_tab_btn active" onclick="switch_tab('status');">状态监控</button>
											<button type="button" id="tab_btn_config" class="et_tab_btn" onclick="switch_tab('config');">基础配置</button>
											<button type="button" id="tab_btn_advanced" class="et_tab_btn" onclick="switch_tab('advanced');">防火墙与保活</button>
											<button type="button" id="tab_btn_logs" class="et_tab_btn" onclick="switch_tab('logs');">运行日志</button>
										</div>

										<!-- TAB 1: STATUS -->
										<div id="panel_status">
											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
												<thead><tr><td colspan="2">运行状态与服务控制</td></tr></thead>
												<tr>
													<th>运行状态</th>
													<td><span id="st_badge"><span class="et_badge_stop">检测中...</span></span> &nbsp; PID: <span id="st_pid">-</span> &nbsp; 运行时长: <span id="st_uptime">-</span></td>
												</tr>
												<tr>
													<th>内存占用 / 核心版本</th>
													<td>RAM: <span id="st_ram">-</span> &nbsp;|&nbsp; Core: <span id="st_core_ver">-</span> &nbsp;|&nbsp; 插件: <span id="st_pkg_ver">-</span></td>
												</tr>
												<tr>
													<th>路由器型号 / 启动模式</th>
													<td><span id="st_model">-</span> &nbsp;|&nbsp; 模式: <span id="st_mode">-</span></td>
												</tr>
												<tr>
													<th>虚拟网卡 (TUN)</th>
													<td><span id="st_tun">-</span></td>
												</tr>
												<tr>
													<th>开机自启动</th>
													<td>
														<input type="checkbox" id="easytier_autostart" style="vertical-align:middle;" />
														<span style="color:#FC0;margin-left:4px;">系统启动 / 拨号后自动启动 EasyTier</span>
														<input type="button" class="button_gen" value="保存自启动" onclick="save_autostart_quick();" style="margin-left:10px;" />
													</td>
												</tr>
												<tr>
													<td colspan="2" style="text-align:center;">
														<input class="button_gen" id="btn_start" onclick="submit_action('start');" type="button" value="启动服务" style="margin:4px;" />
														<input class="button_gen" id="btn_stop" onclick="submit_action('stop');" type="button" value="停止服务" style="margin:4px; display:none;" />
														<input class="button_gen" id="btn_restart" onclick="submit_action('restart');" type="button" value="重启服务" style="margin:4px; display:none;" />
														<input class="button_gen" onclick="fetch_status_detail(); load_conninfo(current_conn_part, true);" type="button" value="刷新诊断" style="margin:4px;" />
													</td>
												</tr>
											</table>

											<div style="margin-top:10px;">
												<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="table-layout:fixed;">
													<thead><tr><td>连接信息与实时诊断 (easytier-cli)</td></tr></thead>
													<tr>
														<td>
															<div class="et_subtabs">
																<button type="button" id="subtab_node" class="et_subtab_btn active" onclick="switch_conn_part('node');">节点信息</button>
																<button type="button" id="subtab_peer" class="et_subtab_btn" onclick="switch_conn_part('peer');">对等节点</button>
																<button type="button" id="subtab_route" class="et_subtab_btn" onclick="switch_conn_part('route');">路由表</button>
																<button type="button" id="subtab_connector" class="et_subtab_btn" onclick="switch_conn_part('connector');">连接器</button>
																<button type="button" id="subtab_stun" class="et_subtab_btn" onclick="switch_conn_part('stun');">STUN</button>
																<button type="button" id="subtab_peer_center" class="et_subtab_btn" onclick="switch_conn_part('peer_center');">节点中心</button>
																<button type="button" id="subtab_vpn_portal" class="et_subtab_btn" onclick="switch_conn_part('vpn_portal');">VPN 门户</button>
																<button type="button" id="subtab_proxy" class="et_subtab_btn" onclick="switch_conn_part('proxy');">子网代理</button>
																<button type="button" id="subtab_acl" class="et_subtab_btn" onclick="switch_conn_part('acl');">ACL</button>
																<button type="button" id="subtab_mapped_listener" class="et_subtab_btn" onclick="switch_conn_part('mapped_listener');">映射监听</button>
																<button type="button" id="subtab_stats" class="et_subtab_btn" onclick="switch_conn_part('stats');">统计</button>
																<button type="button" id="subtab_cmdline" class="et_subtab_btn" onclick="switch_conn_part('cmdline');">启动命令行</button>
															</div>
															<div id="conninfo_box" class="et_cli_box">
																<div class="et_pre">等待查询...</div>
															</div>
														</td>
													</tr>
												</table>
											</div>
										</div>

										<!-- TAB 2: BASIC CONFIG -->
										<div id="panel_config" style="display:none;">
											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
												<thead><tr><td colspan="2">基础组网配置</td></tr></thead>
												<tr>
													<th>启动模式</th>
													<td>
														<select id="easytier_startup_mode" class="input_option" onchange="update_mode_visibility();">
															<option value="cmd">引导表单模式 (命令行参数)</option>
															<option value="config">TOML 配置文件模式</option>
															<option value="web">Web 控制台托管模式 (-w)</option>
														</select>
														<div class="et_hint">引导模式适合快速组网；TOML 模式适合完整自定义或从官网配置器导入。</div>
													</td>
												</tr>
												<tr>
													<th>核心日志级别</th>
													<td>
														<select id="easytier_log_level" class="input_option">
															<option value="off">关闭 (off)</option>
															<option value="error">Error</option>
															<option value="warn" selected="selected">Warning (推荐)</option>
															<option value="info">Info</option>
															<option value="debug">Debug</option>
															<option value="trace">Trace</option>
														</select>
													</td>
												</tr>

												<!-- CMD MODE FIELDS -->
												<tr class="mode_cmd">
													<th>网络名称 (network_name)</th>
													<td><input type="text" id="easytier_network_name" class="input_ss_table" maxlength="64" placeholder="my-easytier-net" /></td>
												</tr>
												<tr class="mode_cmd">
													<th>网络密钥 (network_secret)</th>
													<td>
														<input type="password" id="easytier_network_secret" class="input_ss_table" maxlength="128" placeholder="留空表示无密钥" />
														<input type="button" class="button_gen" value="显示" onclick="toggle_secret_visibility('easytier_network_secret', this);" style="padding:2px 8px;" />
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>自动分配虚拟 IP (DHCP)</th>
													<td>
														<input type="checkbox" id="easytier_ip_dhcp" style="vertical-align:middle;" />
														<span class="et_hint">开启 -d 自动获取虚拟 IP（若开启 --no-tun 且全网无节点带静态 IP，建议改用静态 IPv4）。</span>
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>虚拟 IPv4 地址 (-i)</th>
													<td>
														<input type="text" id="easytier_ipv4" class="input_ss_table" placeholder="10.126.126.1/24" />
														<div class="et_hint">支持 IP 或 CIDR（如 10.126.126.1/24）。</div>
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>虚拟 IPv6 地址 (--ipv6)</th>
													<td><input type="text" id="easytier_ipv6" class="input_ss_table" placeholder="可选，例如 fd00::1/64" /></td>
												</tr>
												<tr class="mode_cmd_web">
													<th>节点主机名 (--hostname)</th>
													<td><input type="text" id="easytier_hostname" class="input_ss_table" placeholder="asus-router" /></td>
												</tr>
												<tr class="mode_cmd_web">
													<th>虚拟网卡名称 (--dev-name)</th>
													<td><input type="text" id="easytier_tunname" class="input_ss_table" style="width:120px;" placeholder="默认 tun0" /></td>
												</tr>
												<tr class="mode_cmd">
													<th>实例名称 (-m)</th>
													<td><input type="text" id="easytier_instance_name" class="input_ss_table" placeholder="default" /></td>
												</tr>
												<tr class="mode_cmd">
													<th>对等节点 (-p)</th>
													<td>
														<textarea id="easytier_peers" rows="3" class="et_textarea input_3_table" placeholder="每行一个节点 URI，例如：&#10;tcp://public.easytier.cn:11010&#10;udp://example.com:11010"></textarea>
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>子网代理 CIDR (-n)</th>
													<td>
														<textarea id="easytier_proxy_networks" rows="3" class="et_textarea input_3_table" placeholder="导出本地局域网给其他节点访问，每行一个网段：&#10;192.168.50.0/24"></textarea>
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>监听模式</th>
													<td>
														<select id="easytier_listener_mode" class="input_option" onchange="update_mode_visibility();">
															<option value="ON">开启监听</option>
															<option value="OFF">仅连接不监听 (--no-listener)</option>
														</select>
													</td>
												</tr>
												<tr class="mode_ports">
													<th>监听端口 (TCP/UDP / WS / WSS / WG / QUIC)</th>
													<td>
														TCP/UDP: <input type="text" id="easytier_tcp_port" class="input_ss_table" style="width:65px;" value="11010" />
														&nbsp;WS: <input type="text" id="easytier_ws_port" class="input_ss_table" style="width:65px;" placeholder="11011" />
														&nbsp;WSS: <input type="text" id="easytier_wss_port" class="input_ss_table" style="width:65px;" placeholder="11012" />
														<br /><br />
														WG: <input type="text" id="easytier_wg_port" class="input_ss_table" style="width:65px;" placeholder="可选" />
														&nbsp;QUIC: <input type="text" id="easytier_quic_port" class="input_ss_table" style="width:65px;" placeholder="可选" />
														<div class="et_hint">留空则不启用对应协议；在 Web 模式下填写此端口可自动配置防火墙放行。</div>
													</td>
												</tr>
												<tr class="mode_cmd">
													<th>RPC 管理端口 (-r)</th>
													<td><input type="text" id="easytier_rpc_portal" class="input_ss_table" style="width:100px;" value="15888" /> <span class="et_hint">默认 15888，用于状态页 easytier-cli 查询。</span></td>
												</tr>

												<!-- CONFIG FILE MODE -->
												<tr class="mode_config" style="display:none;">
													<td colspan="2" style="padding:10px;">
														<div style="font-weight:bold;color:#fff;margin-bottom:6px;">
															TOML 配置文件内容 <span style="font-weight:normal;color:#ccc;font-size:12px;">(/koolshare/configs/easytier.toml)</span>
														</div>
														<textarea id="easytier_config_content" rows="22" wrap="off" class="et_textarea et_textarea_toml input_3_table" autocorrect="off" autocapitalize="off" spellcheck="false" placeholder="请粘贴完整的 EasyTier TOML 配置，或点击下方「插入推荐模板」"></textarea>
														<div style="margin-top:8px;">
															<input type="button" class="button_gen" value="插入推荐模板" onclick="insert_toml_template();" style="margin-right:6px;" />
															<input type="button" class="button_gen" value="校验配置" onclick="submit_action('check_config');" style="margin-right:6px;" />
															<input type="button" class="button_gen" value="清空" onclick="clear_toml_config();" />
														</div>
													</td>
												</tr>

												<!-- WEB CONSOLE MODE -->
												<tr class="mode_web" style="display:none;">
													<th>Web 控制台地址 (-w)</th>
													<td>
														<input type="text" id="easytier_web_config" class="input_ss_table" style="width:92%;" placeholder="udp://config-server.easytier.cn:22020/用户名" />
														<div class="et_hint">EasyTier 2.7+ 必须填写完整 URL，例如 udp://config-server.easytier.cn:22020/your_token。</div>
													</td>
												</tr>
												<tr class="mode_web" style="display:none;">
													<th>设备 UUID (--machine-id)</th>
													<td>
														<input type="text" id="easytier_web_uuid" class="input_ss_table" style="width:92%;" placeholder="留空将自动生成并持久化到 et_machine_id" />
													</td>
												</tr>
											</table>

											<div id="cmd_advanced_section" class="mode_cmd" style="margin-top:10px;">
												<div style="margin-bottom:6px;">
													<button type="button" id="btn_toggle_cmd_adv" class="et_subtab_btn" onclick="toggle_cmd_advanced();">▸ 展开高级命令行参数（MTU / 路由 / 打洞 / 加密 / 门户 / 额外参数）</button>
												</div>
												<div id="cmd_advanced_body" style="display:none;">
													<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
														<thead><tr><td colspan="2">高级命令行参数 (仅引导表单模式生效)</td></tr></thead>
														<tr>
															<th>MTU (--mtu)</th>
															<td><input type="text" id="easytier_mtu" class="input_ss_table" style="width:80px;" placeholder="1360" /> <span class="et_hint">留空默认 1360。</span></td>
														</tr>
														<tr>
															<th>核心模式开关</th>
															<td>
																<label><input type="checkbox" id="easytier_no_tun" /> 无 TUN 模式 (--no-tun)</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_smoltcp" /> 用户态栈 (--use-smoltcp)</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_proxy_forward" /> 禁用内置 NAT (--proxy-forward-by-system)</label>
																<br />
																<label><input type="checkbox" id="easytier_disable_ipv6" /> 禁用 IPv6</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_latency_first" /> 延迟优先 (--latency-first)</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_exit_node" /> 允许作为出口节点</label>
															</td>
														</tr>
														<tr>
															<th>加密、压缩与多线程</th>
															<td>
																默认协议:
																<select id="easytier_default_protocol" class="input_option">
																	<option value="-">默认</option>
																	<option value="tcp">tcp</option>
																	<option value="udp">udp</option>
																	<option value="ws">ws</option>
																	<option value="wss">wss</option>
																</select>
																&nbsp;加密:
																<select id="easytier_encryption_algorithm" class="input_option">
																	<option value="aes-gcm">aes-gcm (默认)</option>
																	<option value="chacha20">chacha20</option>
																	<option value="aes-256-gcm">aes-256-gcm</option>
																	<option value="xor">xor</option>
																	<option value="openssl-aes-gcm">openssl-aes-gcm</option>
																	<option value="openssl-chacha20">openssl-chacha20</option>
																	<option value="openssl-aes-256-gcm">openssl-aes-256-gcm</option>
																</select>
																&nbsp;压缩:
																<select id="easytier_compression" class="input_option">
																	<option value="none">无</option>
																	<option value="zstd">zstd</option>
																</select>
																<br /><br />
																<label><input type="checkbox" id="easytier_disable_encryption" /> 禁用加密 (-u)</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_multi_thread" /> 启用多线程</label>&nbsp;&nbsp;
																线程数: <input type="text" id="easytier_multi_thread_count" class="input_ss_table" style="width:55px;" placeholder="2" />
															</td>
														</tr>
														<tr>
															<th>P2P 打洞与 KCP/QUIC 代理</th>
															<td>
																<label><input type="checkbox" id="easytier_disable_p2p" /> 禁用 P2P</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_p2p_only" /> 仅 P2P</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_lazy_p2p" /> Lazy P2P</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_need_p2p" /> Need P2P</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_disable_upnp" /> 禁用 UPnP</label>
																<br />
																<label><input type="checkbox" id="easytier_disable_udp" /> 禁用 UDP 打洞</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_disable_tcp" /> 禁用 TCP 打洞</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_disable_sym" /> 禁用对称 NAT 打洞</label>
																<br />
																<label><input type="checkbox" id="easytier_kcp_proxy" /> 启用 KCP 代理</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_kcp_input" /> 禁用 KCP 入站</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_quic_proxy" /> 启用 QUIC 代理</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_quic_input" /> 禁用 QUIC 入站</label>
																<br />
																<label><input type="checkbox" id="easytier_disable_relay_kcp" /> 禁用中继 KCP</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_relay_kcp" /> 允许异网中继 KCP</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_disable_relay_quic" /> 禁用中继 QUIC</label>&nbsp;&nbsp;
																<label><input type="checkbox" id="easytier_relay_quic" /> 允许异网中继 QUIC</label>
															</td>
														</tr>
														<tr>
															<th>打洞端口白名单 &amp; STUN 服务器</th>
															<td>
																UDP 白名单: <input type="text" id="easytier_udp_white_port" class="input_ss_table" style="width:120px;" placeholder="如 53,5000-6000" />
																&nbsp;TCP 白名单: <input type="text" id="easytier_tcp_white_port" class="input_ss_table" style="width:120px;" placeholder="可选" />
																<br /><br />
																UDP STUN (每行一个):<br />
																<textarea id="easytier_stun_servers" rows="2" class="et_textarea input_3_table" placeholder="留空使用内置 STUN"></textarea>
																TCP STUN (每行一个):<br />
																<textarea id="easytier_tcp_stun_servers" rows="2" class="et_textarea input_3_table" placeholder="留空使用内置 TCP STUN"></textarea>
															</td>
														</tr>
														<tr>
															<th>SOCKS5 / Magic DNS / 中继策略</th>
															<td>
																SOCKS5 端口: <input type="text" id="easytier_socks_port" class="input_ss_table" style="width:80px;" placeholder="如 1080" />
																&nbsp;&nbsp;<label><input type="checkbox" id="easytier_bind_device" /> 绑定物理网卡</label>
																&nbsp;&nbsp;<label><input type="checkbox" id="easytier_private_mode" /> 私有模式</label>
																&nbsp;&nbsp;<label><input type="checkbox" id="easytier_relay_all" /> 转发所有 RPC</label>
																<br /><br />
																<label><input type="checkbox" id="easytier_accept_dns" /> 启用 Magic DNS</label>
																&nbsp;顶级域: <input type="text" id="easytier_tld_dns_zone" class="input_ss_table" style="width:100px;" placeholder="et.net." />
																&nbsp;&nbsp;<label><input type="checkbox" id="easytier_relay_network" /> 仅转发白名单网络</label>
																<br /><br />
																中继白名单 (每行一个通配符):<br />
																<textarea id="easytier_whitelist" rows="2" class="et_textarea input_3_table" placeholder="例如 * 或 corp-*"></textarea>
															</td>
														</tr>
														<tr>
															<th>手动路由 / 出口节点 / 映射监听 / 端口转发</th>
															<td>
																手动路由 CIDR (每行一个):<br />
																<textarea id="easytier_manual_routes" rows="2" class="et_textarea input_3_table" placeholder="192.168.0.0/16"></textarea>
																出口节点虚拟 IP (每行一个):<br />
																<textarea id="easytier_exit_nodes" rows="2" class="et_textarea input_3_table" placeholder="10.126.126.2"></textarea>
																公网映射监听 (--mapped-listeners):<br />
																<textarea id="easytier_mapped_listeners" rows="2" class="et_textarea input_3_table" placeholder="tcp://1.2.3.4:11010"></textarea>
																端口转发 (--port-forward):<br />
																<textarea id="easytier_port_forward" rows="2" class="et_textarea input_3_table" placeholder="udp://0.0.0.0:12345/10.126.126.1:23456"></textarea>
															</td>
														</tr>
														<tr>
															<th>速率限制与 RPC 白名单</th>
															<td>
																异网中继限速 (BPS): <input type="text" id="easytier_foreign_relay_bps_limit" class="input_ss_table" style="width:110px;" placeholder="不限" />
																&nbsp;入站限速 (BPS): <input type="text" id="easytier_instance_recv_bps_limit" class="input_ss_table" style="width:110px;" placeholder="不限" />
																<br /><br />
																RPC 白名单: <input type="text" id="easytier_rpc_portal_whitelist" class="input_ss_table" style="width:260px;" placeholder="127.0.0.1/32,::1/128" />
															</td>
														</tr>
														<tr>
															<th>WireGuard VPN 门户</th>
															<td>
																监听地址: <input type="text" id="easytier_vpn_portal" class="input_ss_table" style="width:220px;" placeholder="wg://0.0.0.0:11011" />
																&nbsp;门户私钥: <input type="password" id="easytier_vpn_portal_private_key" class="input_ss_table" style="width:200px;" placeholder="Base64 32-byte key" />
																<br /><br />
																门户客户端 (每行一条 NAME=CIDR):<br />
																<textarea id="easytier_vpn_portal_clients" rows="2" class="et_textarea input_3_table" placeholder="client1=10.14.14.1/24"></textarea>
															</td>
														</tr>
														<tr>
															<th>额外命令行参数</th>
															<td><input type="text" id="easytier_extra_args" class="input_ss_table" style="width:92%;" placeholder="例如 --use-smoltcp --disable-p2p" /></td>
														</tr>
													</table>
												</div>
											</div>

											<div class="apply_gen" style="margin-top:10px;">
												<input class="button_gen" onclick="submit_action('save_config');" type="button" value="保存配置" style="margin:4px;" />
												<input class="button_gen" onclick="submit_action('restart');" type="button" value="保存并应用 (重启)" style="margin:4px;" />
											</div>
										</div>

										<!-- TAB 3: FIREWALL & WATCHDOG -->
										<div id="panel_advanced" style="display:none;">
											<div class="et_hint" style="margin-bottom:8px;">以下防火墙规则与定时保活看门狗对所有启动模式（引导表单 / TOML 配置文件 / Web 控制台）均通用生效。</div>

											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
												<thead><tr><td colspan="2">防火墙自动放行与 NAT 转发</td></tr></thead>
												<tr>
													<th>启用自动防火墙规则</th>
													<td>
														<input type="checkbox" id="easytier_auto_firewall" checked="checked" />
														<span class="et_hint">在启动和路由器防火墙重载 (N99 nat-start) 时自动维护 iptables 规则，停止时清理。</span>
													</td>
												</tr>
												<tr>
													<th>转发与端口策略</th>
													<td>
														<label><input type="checkbox" id="easytier_fw_tun_input" checked="checked" /> 允许 TUN 访问路由器 (INPUT)</label>&nbsp;&nbsp;
														<label><input type="checkbox" id="easytier_fw_et_to_lan" checked="checked" /> 允许 TUN -&gt; LAN (br0)</label>&nbsp;&nbsp;
														<label><input type="checkbox" id="easytier_fw_lan_to_et" checked="checked" /> 允许 LAN -&gt; TUN</label>
														<br />
														<label><input type="checkbox" id="easytier_fw_et_to_wan" /> 允许 TUN -&gt; WAN (出口转发)</label>&nbsp;&nbsp;
														<label><input type="checkbox" id="easytier_fw_masq" checked="checked" /> 启用 TUN 出站 NAT 伪装 (MASQUERADE)</label>&nbsp;&nbsp;
														<label><input type="checkbox" id="easytier_fw_wan_ports" checked="checked" /> 自动放行 WAN 监听端口</label>
													</td>
												</tr>
											</table>

											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:10px;">
												<thead><tr><td colspan="2">连通性看门狗 (Watchdog)</td></tr></thead>
												<tr>
													<th>启用定时保活检测</th>
													<td>
														<input type="checkbox" id="easytier_check_enable" />
														<span class="et_hint">先检测公网 (223.5.5.5) 连通后再 Ping 下方虚拟网目标 IP，全部超时则自动重启服务。</span>
													</td>
												</tr>
												<tr>
													<th>检测目标虚拟 IP / 间隔(分钟)</th>
													<td>
														<textarea id="easytier_check_ips" rows="2" class="et_textarea input_3_table" style="width:65%;vertical-align:middle;" placeholder="每行一个目标虚拟 IP，如 10.126.126.2"></textarea>
														&nbsp;间隔: <input type="text" id="easytier_check_interval" class="input_ss_table" style="width:55px;" value="2" /> 分钟
													</td>
												</tr>
											</table>

											<div class="apply_gen" style="margin-top:10px;">
												<input class="button_gen" onclick="submit_action('save_config');" type="button" value="保存配置" style="margin:4px;" />
												<input class="button_gen" onclick="submit_action('restart');" type="button" value="保存并应用 (重启)" style="margin:4px;" />
											</div>
										</div>

										<!-- TAB 4: LOGS -->
										<div id="panel_logs" style="display:none;">
											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
												<thead><tr><td>日志查看</td></tr></thead>
												<tr>
													<td>
														<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:6px;margin-bottom:8px;">
															<div>
																<button type="button" id="log_tab_plugin" class="et_subtab_btn active" onclick="switch_log_type('plugin');">插件操作日志</button>
																<button type="button" id="log_tab_runtime" class="et_subtab_btn" onclick="switch_log_type('runtime');">核心运行日志 (最近400行)</button>
															</div>
															<div>
																<label style="margin-right:8px;"><input type="checkbox" id="log_autorefresh_chk" onchange="toggle_log_autorefresh();" /> 自动刷新</label>
																<input type="button" class="button_gen" value="刷新" onclick="refresh_log_view();" style="padding:2px 10px;" />
																<input type="button" class="button_gen" value="清空运行日志" onclick="submit_action('clear_runtime_log');" style="padding:2px 10px;" />
															</div>
														</div>
														<textarea id="inline_log_area" rows="24" wrap="off" readonly="readonly" class="et_textarea et_textarea_log input_3_table" style="width:98%;background:rgba(0,0,0,0.45);color:#e8e8e8;"></textarea>
													</td>
												</tr>
											</table>
										</div>

									</td>
								</tr>
							</table>
						</td>
					</tr>
				</table>
			</td>
			<td width="10" align="center" valign="top"></td>
		</tr>
	</table>
	<div id="footer"></div>
</body>
</html>

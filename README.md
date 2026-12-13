# EasyTier for KoolCenter / Asuswrt-Merlin

[EasyTier](https://github.com/EasyTier/EasyTier) 华硕路由器 KoolCenter / KoolShare 软件中心插件（适用于梅林改版固件与官改固件）。借鉴 Magic Catling 2 的架构精简方式，仅发布 **ARM64 / ARM32 两个通用离线安装包**，零重复构建，全平台 `.valid` 自动兼容。

## 特性亮点

- **极简双包全兼容**：仅需区分 **ARM64 (`easytier_arm64.tar.gz`)** 与 **ARM32 (`easytier_arm32.tar.gz`)**，多行 `.valid` 自动匹配 `hnd` / `mtk` / `ipq64` / `qca` / `ipq32` / `arm` 软件中心校验，内置 `easytier-core` 与 `easytier-cli`。
- **三种启动模式**：
  - **引导表单模式（命令行）**：可视化配置网络名称、密钥、虚拟 IP、对等节点、子网代理、P2P/KCP/QUIC 打洞、SOCKS5、Magic DNS、VPN 门户与限速等完整参数。
  - **TOML 配置文件模式**：支持从 [EasyTier 官方配置生成器](https://easytier.cn/assistant/) 导入配置、一键插入推荐模板与 `--check-config` 语法校验。
  - **Web 控制台模式 (`-w`)**：对接 [EasyTier Web 控制台](https://easytier.cn/web)，自动生成并持久化 `et_machine_id`。
- **实时状态与诊断面板**：展示 PID、运行时长、内存占用、TUN 网卡流量，内置 `easytier-cli` 全分页诊断视图（Node / Peer / Route / Connector / STUN / Peer Center / VPN Portal / Proxy / ACL / Mapped Listener / Stats / Cmdline），支持 3 秒查询缓存。
- **防火墙与开机/NAT 联动**：`S99easytier.sh` 处理开机自启，`N99easytier.sh` 在 `nat-start` / 防火墙重载时幂等重放 iptables 规则（不会误杀服务）；内置 `cru` 定时看门狗与运行日志轮转。
- **全皮肤适配**：原生适配 `ASUSWRT`、`ROG`、`TUF`、`TS` 四套软件中心皮肤。

---

## 安装包与路由器对照表

每个安装包默认内置 2 个静态编译可执行文件（`easytier-core` 约 5.7–5.9 MB + `easytier-cli` 约 2.3–2.4 MB；本地构建时设置 `INCLUDE_CLI=0` 可仅保留核心二进制）：

| 安装包文件名 | `.valid` 覆盖平台 | 上游二进制（静态 ELF） | 运行架构 (`uname -m`) | 适用路由器型号 |
| :--- | :--- | :--- | :--- | :--- |
| **`easytier_arm64.tar.gz`** | `hnd`、`mtk`、`ipq64` | `easytier-linux-aarch64` | `aarch64` | **RT-AX86U**、**RT-AX86U-PRO**、**RT-AX88U**、**GT-AX11000**、**GT-AX11000 PRO**、**RT-BE86U**、**RT-BE88U**、RT-AC86U、RT-AX68U、GT-AX6000、ZenWiFi Pro XT12、TX-AX6000、GS7、TUF-BE6500 等 |
| **`easytier_arm32.tar.gz`** | `qca`、`hnd`、`ipq32` | `easytier-linux-armv7` | `armv7l` / `armv7` | **RT-AX89X**、TUF-AX3000/5400、RT-AX58U、RT-AX82U、ZenWiFi XT8、ZenWiFi BD4 等 |

---

## 安装方法

### 方式一：软件中心离线安装（推荐）
1. 前往 [Releases](../../releases) 下载对应架构的安装包：
   - **ARM64 平台**（AX86U / AX86U-PRO / AX88U / GT-AX11000 / GT-AX11000 PRO / BE86U / BE88U 等）：`easytier_arm64.tar.gz`
   - **ARM32 平台**（AX89X / 32 位 HND / IPQ32 等）：`easytier_arm32.tar.gz`
2. 登录路由器管理后台 → **软件中心** → **离线安装**，上传压缩包并等待安装完成。
3. 若部分新版 KoolCenter 软件中心提示离线包关键词拦截，请参考社区通用处理方式放行离线安装后再上传。

### 方式二：SSH 手动安装
```sh
# 以 ARM64 路由器为例，上传 easytier_arm64.tar.gz 到 /tmp 后执行：
cd /tmp
rm -rf /tmp/easytier
tar -xzvf /tmp/easytier_arm64.tar.gz -C /tmp
sh /tmp/easytier/install.sh
```

---

## 命令行管理

```sh
/koolshare/scripts/easytier_config.sh start     # 启动服务并应用防火墙规则
/koolshare/scripts/easytier_config.sh stop      # 停止服务并清理防火墙与看门狗任务
/koolshare/scripts/easytier_config.sh restart   # 重启服务
/koolshare/scripts/easytier_config.sh status    # 查询服务运行状态
/koolshare/scripts/uninstall_easytier.sh        # 彻底卸载插件
```

---

## 本地构建与测试

插件版本号采用 **`<EasyTier版本>-<插件patch>`** 格式（默认读取 [VERSION](VERSION)，例如 `2.6.4-1`）。

```sh
# 打包 ARM64 与 ARM32 两个安装包并生成 version.json.js / MD5SUMS / SHA256SUMS
./build.sh all

# 单独构建某一个架构包
./build.sh arm64
./build.sh arm32

# 指定 EasyTier 版本 / 插件 patch 版本 / 不包含 easytier-cli
INCLUDE_CLI=0 EASYTIER_VERSION=2.6.4 PLUGIN_PATCH=2 ./build.sh all

# 语法检查与完整回归测试（含全 8 款机型 install.sh 矩阵校验）
make lint
make test
```

---

## 常见问题

- **`--no-tun` 模式下 `easytier-cli peer` 的 `ipv4` 为空**：当全网没有任何节点持有虚拟 IP 时，`dhcp = true` 会持续等待分配；建议为主路由配置静态虚拟 IP（如 `10.126.126.1/24`），其余节点依次递增。
- **防火墙未放行或重拨后无法访问路由器 LAN**：请确认在「防火墙与保活」中开启了「自动防火墙规则」，插件会在 `N99easytier.sh`（`nat-start`）触发时自动幂等补齐 `iptables` 规则。
- **日志查看**：
  - 插件操作日志：`/tmp/upload/easytier_log.txt`
  - 核心运行日志：`/tmp/upload/easytier_runtime.log`

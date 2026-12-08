# BE10000 Status Console

小米 BE10000 (IPQ9574) 刷 ImmortalWrt/OpenWrt 后的 1:1 深色科技风状态监控面板。
单文件 HTML + 只读 CGI，全部数据来自路由器本机 ubus/`/proc`，浏览器零凭据。

访问：`http://<路由器IP>/status.html`

## 功能

- 系统概况 / 接口状态（WAN 独占首行）/ WAN 连接信息（含 ping 延迟抖动丢包）
- WAN 实时速率（物理 WAN 口 1 秒差分 + 60 点真实历史，服务端维护）
- CPU（使用率/温度/频率）/ 内存 / 流量统计 / WiFi（SSID+客户端数）
- 终端流量排名（DHCP 租约）/ 应用协议流量（conntrack 按端口分类，非 DPI）
- 内嵌设备图 + MI logo + 粒子/扫描线/极光动效，官方面板 1:1 复刻

## 一键安装（推荐）

在路由器上执行（国内自动走 ghfast 镜像）：

```sh
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/sqchr888/be10000-status/main/install.sh | sh
```

境外/直连：

```sh
curl -fsSL https://raw.githubusercontent.com/sqchr888/be10000-status/main/install.sh | sh
```

卸载：

```sh
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/sqchr888/be10000-status/main/install.sh | sh -s remove
```

脚本自动下载 `files/www/status.html` 和 `files/www/cgi-bin/luci-status-api`，
安装到 `/www/`，设好权限、清缓存，打印访问地址。可用 `BE10000_BASE` 环境变量覆盖下载源。

## apk 包（国内离线分发用）

标准 ImmortalWrt apk v3 包由 GitHub Actions 编译产出：

- 每次 `git tag v*` 或手动触发 workflow（`.github/workflows/build-apk.yml`）
- 产物 `be10000-status-1.0.0-r1.apk` 自动发布到 GitHub Release
- 国内从镜像下载 Release 附件（ghfast / 其它 GitHub 加速站）

在路由器上：

```sh
apk add --allow-untrusted be10000-status-1.0.0-r1.apk
apk del be10000-status
```

apk 是 Alpine/ImmortalWrt 的 ADB v3 二进制格式，运行时 `apk-tools` 无打包子命令，
必须在 SDK 构建环境生成 —— workflow 里用 ImmortalWrt 25.12 SDK 完成。
包标记为 `PKGARCH:=all`，与 CPU 架构无关，aarch64/x86 均可安装。

> 注：ImmortalWrt 24.10 及更早版本使用 ipk 格式，只有 25.12+ 才产 apk。

## 本地也可直接装

```sh
cd <repo> && sh install.sh          # 用仓库内的 files/ 安装（无需网络）
sh install.sh remove                # 卸载
```

## 隐私

已去除所有真实公网 IP / SSID / PPPoE 账号 / 设备名 / MAC；运行时数据全部动态采集。
面板不鉴权，仅建议 LAN 内使用。

## 兼容

Xiaomi BE10000 + ImmortalWrt 25.12+ / OpenWrt 25.12+（apk 包管理器），架构 aarch64_cortex-a53。
- 25.12+（apk）：可用 apk 包安装，或直接跑一键安装脚本
- 24.10 及更早（opkg）：请用一键安装脚本（脚本不依赖包管理器）

其它固件 ubus 方法名不同时改 CGI 里对应 `ubus call` 一行即可。

## 许可

MIT — 详见 [LICENSE](LICENSE)。

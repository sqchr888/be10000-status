#!/bin/sh
# BE10000 Status Console — 一键安装（GitHub 仓库版）
# 用法:
#   curl -fsSL https://raw.githubusercontent.com/sqchr888/be10000-status/main/install.sh | sh
#   国内: curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/sqchr888/be10000-status/main/install.sh | sh
#   sh -c "$(curl ...)" remove   # 卸载

set -e
REPO_RAW="${BE10000_REPO_RAW:-https://ghfast.top/https://raw.githubusercontent.com/sqchr888/be10000-status/main}"
BASE="${BE10000_BASE:-$REPO_RAW}"
ACTION="${1:-install}"

STATUS=/www/status.html
CGI=/www/cgi-bin/luci-status-api
CACHE="/tmp/luci-status-latency /tmp/luci-status-latency.val /tmp/luci-status-ratehist /tmp/luci-status-ratehist2 /tmp/luci-status-apps /tmp/luci-status-apps.ts"

dl() {  # url -> stdout
  if command -v wget >/dev/null 2>&1; then wget -qO- "$1"
  elif command -v curl >/dev/null 2>&1; then curl -fsSL "$1"
  else echo "need wget or curl" >&2; return 1; fi
}

case "$ACTION" in
  remove|uninstall|del)
    echo "[be10000-status] uninstalling..."
    rm -f "$STATUS" "$CGI"; rm -f $CACHE 2>/dev/null || true
    if command -v apk >/dev/null 2>&1; then
      apk info -e be10000-status >/dev/null 2>&1 && apk del --no-cache be10000-status >/dev/null 2>&1 || true
    fi
    echo "[be10000-status] removed"
    ;;
  install|update|*)
    echo "[be10000-status] downloading..."
    mkdir -p /www/cgi-bin /tmp/be10000-install
    T=/tmp/be10000-install
    if ! dl "$BASE/files/www/status.html" > "$T/status.html"; then
      echo "download failed; set BE10000_BASE=<raw-url-prefix>" >&2; exit 1
    fi
    if ! dl "$BASE/files/www/cgi-bin/luci-status-api" > "$T/luci-status-api"; then
      echo "download cgi failed" >&2; exit 1
    fi
    cp -f "$T/status.html" "$STATUS"
    cp -f "$T/luci-status-api" "$CGI"
    chmod 0644 "$STATUS"; chmod 0755 "$CGI"
    rm -f $CACHE 2>/dev/null || true
    rm -rf "$T"
    IP=$(uci get network.lan.ipaddr 2>/dev/null | cut -d/ -f1); [ -z "$IP" ] && IP=192.168.1.1
    echo "[be10000-status] installed: http://$IP/status.html"
    ;;
esac

include $(TOPDIR)/rules.mk

PKG_NAME:=be10000-status
PKG_VERSION:=1.0.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_MAINTAINER:=Local

include $(INCLUDE_DIR)/package.mk

define Package/be10000-status
  SECTION:=luci
  CATEGORY:=LuCI
  SUBCATEGORY:=LuCI
  TITLE:=BE10000 OpenWrt status console
  DEPEND:=
  PKGARCH:=all
endef

define Package/be10000-status/description
A single-file dark sci-fi status console for Xiaomi BE10000 running
ImmortalWrt/OpenWrt, with a read-only CGI that collects live ubus data.
Endpoints: /status.html and /cgi-bin/luci-status-api?all
endef

define Build/Compile
	true
endef

define Package/be10000-status/install
	$(INSTALL_DIR) $(1)/www
	$(INSTALL_DATA) ./files/www/status.html $(1)/www/status.html
	$(INSTALL_DIR) $(1)/www/cgi-bin
	$(INSTALL_BIN) ./files/www/cgi-bin/luci-status-api $(1)/www/cgi-bin/luci-status-api
endef

define Package/be10000-status/postinst
#!/bin/sh
chmod 0755 /www/cgi-bin/luci-status-api 2>/dev/null || true
rm -f /tmp/luci-status-* 2>/dev/null || true
exit 0
endef

define Package/be10000-status/prerm
#!/bin/sh
rm -f /tmp/luci-status-* 2>/dev/null || true
exit 0
endef

$(eval $(call BuildPackage,be10000-status))

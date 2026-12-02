#!/bin/bash
#=================================================
# Official OpenWrt 25.12.6 DIY Custom Settings
#=================================================

set -e

echo "========== 开始执行 OpenWrt 25.12.6 自定义配置 =========="

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OPENWRT_DIR="$ROOT_DIR/openwrt"
BUILD_CONFIG="$OPENWRT_DIR/.config"

if [ ! -d "$OPENWRT_DIR" ]; then
    echo "[ERROR] 找不到 OpenWrt 源码目录：$OPENWRT_DIR"
    exit 1
fi

if [ ! -f "$BUILD_CONFIG" ]; then
    echo "[ERROR] 找不到编译配置：$BUILD_CONFIG"
    exit 1
fi

echo "[PASS] OpenWrt 源码目录正常"
echo "[PASS] OpenWrt 编译配置正常"

#=================================================
# 设置 Argon 为 LuCI 默认主题
#=================================================
LUCI_DEFAULTS_DIR="$OPENWRT_DIR/package/base-files/files/etc/uci-defaults"
mkdir -p "$LUCI_DEFAULTS_DIR"

cat > "$LUCI_DEFAULTS_DIR/99-xiaowalu-theme" <<'THEME_EOF'
#!/bin/sh

uci -q batch <<'EOF_UCI'
set luci.main.mediaurlbase='/luci-static/argon'
commit luci
EOF_UCI

exit 0
THEME_EOF

chmod +x "$LUCI_DEFAULTS_DIR/99-xiaowalu-theme"

echo "[PASS] LuCI 默认主题已设置为 Argon"

#=================================================
# 设置默认 LAN IP 和 Hostname
#=================================================
CONFIG_GENERATE="$OPENWRT_DIR/package/base-files/files/bin/config_generate"

sed -i \
    -e 's/192\.168\.1\.1/192.168.1.88/g' \
    -e "s/hostname='OpenWrt'/hostname='Xiaowalu'/g" \
    "$CONFIG_GENERATE"

echo "[PASS] 默认 LAN IP 已设置为 192.168.1.88"
echo "[PASS] Hostname 已设置为 Xiaowalu"



#=================================================
# 设置 generic x86 固定网口映射
# eth0 = WAN, eth1 = LAN, 其他网口默认不配置
#=================================================
X86_NETWORK="$OPENWRT_DIR/target/linux/x86/base-files/etc/board.d/02_network"

if ! grep -q "^generic)" "$X86_NETWORK"; then
    sed -i "/^esac$/i\\
generic)\\
        ucidef_set_interfaces_lan_wan \"eth1\" \"eth0\"\\
        ;;" "$X86_NETWORK"
fi

echo "[PASS] generic x86 网口映射已设置：eth0=WAN，eth1=LAN"


#=================================================
# 自定义固件版本
#=================================================
BUILD_DATE="$(date +%Y.%m.%d)"
VERSION_MK="$OPENWRT_DIR/include/version.mk"

sed -i "s|,r33311-981c978eff)|,by xiaowalu ${BUILD_DATE})|" "$VERSION_MK"

echo "[PASS] 固件版本：OpenWrt 25.12.6 by xiaowalu ${BUILD_DATE}"

echo "========== OpenWrt 25.12.6 自定义配置完成 =========="

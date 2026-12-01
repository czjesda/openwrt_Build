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

echo "========== OpenWrt 25.12.6 自定义配置完成 =========="

#!/bin/bash
#=================================================
# Official OpenWrt 25.12。6 DIY Custom Settings
#=================================================

set -e

echo "========== 开始执行 OpenWrt 25.12.6 自定义配置 =========="
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OPENWRT_DIR="$ROOT_DIR/openwrt"

CONFIG_GENERATE="$OPENWRT_DIR/package/base-files/files/bin/config_generate"
BUILD_CONFIG="$OPENWRT_DIR/.config"

if [ ! -d "$OPENWRT_DIR" ]; then
    echo "[ERROR] 找不到 OpenWrt 源码目录：$OPENWRT_DIR"
    exit 1
fi

if [ ! -f "$BUILD_CONFIG" ]; then
    echo "[ERROR] 找不到编译配置：$BUILD_CONFIG"
    exit 1
fi

echo "[PASS] OpenWrt 25.12 源码目录正常"
echo "[PASS] OpenWrt 25.12 编译配置正常"

# 清理当前官方 OpenWrt 构建不需要的代理组件
sed -i \
    -e '/^CONFIG_PACKAGE_dae=y$/d' \
    -e '/^CONFIG_PACKAGE_daed=y$/d' \
    -e '/^CONFIG_PACKAGE_luci-app-daede=y$/d' \
    -e '/^CONFIG_PACKAGE_luci-i18n-daede-zh-cn=y$/d' \
    -e '/^CONFIG_PACKAGE_clashoo=y$/d' \
    -e '/^CONFIG_PACKAGE_luci-app-clashoo=y$/d' \
    -e '/^CONFIG_PACKAGE_luci-i18n-clashoo-zh-cn=y$/d' \
    -e '/^CONFIG_PACKAGE_sing-box=y$/d' \
    -e '/^CONFIG_SING_BOX_/d' \
    "$BUILD_CONFIG"

cat >> "$BUILD_CONFIG" <<'EOF'
# CONFIG_PACKAGE_dae is not set
# CONFIG_PACKAGE_daed is not set
# CONFIG_PACKAGE_luci-app-daede is not set
# CONFIG_PACKAGE_luci-i18n-daede-zh-cn is not set
# CONFIG_PACKAGE_clashoo is not set
# CONFIG_PACKAGE_luci-app-clashoo is not set
# CONFIG_PACKAGE_luci-i18n-clashoo-zh-cn is not set
# CONFIG_PACKAGE_sing-box is not set
EOF

echo "[PASS] 已禁用 dae、daed、Clashoo 和 sing-box"
echo "========== OpenWrt 25.12 自定义配置完成 =========="

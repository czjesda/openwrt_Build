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

echo "========== OpenWrt 25.12 自定义配置完成 =========="

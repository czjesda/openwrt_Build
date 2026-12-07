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
# 设置 Carbon 为 LuCI 默认主题
#=================================================
LUCI_DEFAULTS_DIR="$OPENWRT_DIR/package/base-files/files/etc/uci-defaults"
mkdir -p "$LUCI_DEFAULTS_DIR"
cat > "$LUCI_DEFAULTS_DIR/99-xiaowalu-theme" <<'THEME_EOF'
#!/bin/sh
uci -q batch <<'EOF_UCI'
set luci.main.mediaurlbase='/luci-static/carbon'
commit luci
EOF_UCI
exit 0
THEME_EOF
chmod +x "$LUCI_DEFAULTS_DIR/99-xiaowalu-theme"
echo "[PASS] LuCI 默认主题已设置为 carbon"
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
# Generic x86 默认网络
# eth0 = WAN/WAN6
# eth1 = LAN
# 其他网口默认不加入 LAN
#=================================================
X86_NETWORK="$OPENWRT_DIR/target/linux/x86/base-files/etc/board.d/02_network"
if [ -f "$X86_NETWORK" ]; then
    python3 - "$X86_NETWORK" <<'PYNET'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text()
old = '''        ;;
esac
board_config_flush
'''
new = '''        ;;
*)
        ucidef_set_interfaces_lan_wan "eth1" "eth0"
        ;;
esac
board_config_flush
'''
if new in text:
    print("[INFO] generic x86 默认网络规则已经存在")
elif old not in text:
    raise SystemExit("[ERROR] 未找到 02_network 默认分支插入位置")
else:
    path.write_text(text.replace(old, new, 1))
    print("[PASS] generic x86 默认网络已设置：eth0=WAN，eth1=LAN")
PYNET

    if ! grep -q 'ucidef_set_interfaces_lan_wan "eth1" "eth0"' "$X86_NETWORK"; then
        echo "[ERROR] generic x86 默认网络规则写入失败"
        exit 1
    fi

    echo "[PASS] generic x86 默认网络规则验证成功"
else
    echo "[ERROR] 找不到 x86 网络初始化文件：$X86_NETWORK"
    exit 1
fi
#=================================================
# 自定义固件版本
#=================================================
BUILD_DATE="$(date +%Y.%m.%d)"
VERSION_MK="$OPENWRT_DIR/include/version.mk"
sed -i "s|,r33311-981c978eff)|,by xiaowalu ${BUILD_DATE})|" "$VERSION_MK"
echo "[PASS] 固件版本：OpenWrt 25.12.6 by xiaowalu ${BUILD_DATE}"
echo "========== OpenWrt 25.12.6 自定义配置完成 =========="

#!/bin/bash
set -euo pipefail

echo "========== 启动 tmate SSH 调试 =========="

TIMEOUT=10800
CHECK_INTERVAL=30
END_FILE="${GITHUB_WORKSPACE}/end-session"

# 安装 tmate
if ! command -v tmate >/dev/null 2>&1; then
    echo "[INFO] 正在安装 tmate..."
    sudo apt-get update -qq
    sudo apt-get install -y tmate
fi

echo "[PASS] tmate 已就绪"

# 创建独立会话
SESSION_ID="openwrt-debug-${GITHUB_RUN_ID:-manual}"
TMATE_SOCK="/tmp/tmate-${SESSION_ID}.sock"

cleanup() {
    echo ""
    echo "[INFO] 正在关闭 tmate 会话..."
    if [ -S "$TMATE_SOCK" ]; then
        tmate -S "$TMATE_SOCK" kill-server 2>/dev/null || true
    fi
    rm -f "$TMATE_SOCK"
}

trap cleanup EXIT INT TERM

rm -f "$END_FILE"
rm -f "$TMATE_SOCK"

echo "[INFO] 正在创建 tmate 会话..."

tmate -S "$TMATE_SOCK" new-session -d -s "$SESSION_ID"

# 设置进入 SSH 后的默认目录
tmate -S "$TMATE_SOCK" send-keys \
    "cd '${GITHUB_WORKSPACE}'" C-m

echo "[INFO] 等待 tmate 服务器分配连接地址..."

tmate -S "$TMATE_SOCK" wait tmate-ready

SSH_CMD="$(tmate -S "$TMATE_SOCK" display -p '#{tmate_ssh}')"

if [ -z "$SSH_CMD" ]; then
    echo "[ERROR] 未能获取 tmate SSH 连接命令"
    exit 1
fi

echo ""
echo "============================================================"
echo "                 SSH 调试会话已启动"
echo "============================================================"
echo ""
echo "连接命令："
echo ""
echo "$SSH_CMD"
echo ""
echo "工作目录："
echo "$GITHUB_WORKSPACE"
echo ""
echo "会话最长时间：180 分钟"
echo ""
echo "结束调试："
echo "touch ${END_FILE}"
echo ""
echo "注意："
echo "SSH 客户端断开后，只要此 Workflow 仍在运行，"
echo "可以再次使用上面的同一条 tmate SSH 命令重新连接。"
echo ""
echo "============================================================"

ELAPSED=0

while [ "$ELAPSED" -lt "$TIMEOUT" ]; do

    if [ -f "$END_FILE" ]; then
        echo "[INFO] 检测到 end-session，结束 SSH 调试。"
        exit 0
    fi

    if ! tmate -S "$TMATE_SOCK" has-session -t "$SESSION_ID" 2>/dev/null; then
        echo "[ERROR] tmate 会话意外终止。"
        exit 1
    fi

    sleep "$CHECK_INTERVAL"
    ELAPSED=$((ELAPSED + CHECK_INTERVAL))

    if (( ELAPSED % 300 == 0 )); then
        REMAINING=$(( (TIMEOUT - ELAPSED) / 60 ))
        echo "[INFO] SSH 调试会话仍在运行，剩余约 ${REMAINING} 分钟"
        echo "[INFO] 连接命令：$SSH_CMD"
    fi
done

echo "[INFO] SSH 调试已达到 180 分钟上限。"

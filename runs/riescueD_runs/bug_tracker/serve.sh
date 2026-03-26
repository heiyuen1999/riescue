#!/bin/bash
# Riescue Bug Tracker Dashboard Server
# 使用方法: ./serve.sh 或 python3 -m http.server 8000

cd "$(dirname "$0")"

PORT=8000
echo "============================================"
echo "  Riescue Bug Tracker Dashboard"
echo "============================================"
echo ""
echo "服务启动中..."
echo "访问地址: http://localhost:$PORT"
echo ""
echo "按 Ctrl+C 停止服务"
echo "============================================"

python3 -m http.server $PORT

#!/bin/bash
set -e

echo "🔨 编译 MouseRecorder..."
cd "$(dirname "$0")"

swift build -c release 2>&1

echo ""
echo "✅ 编译成功！"
echo "📦 可执行文件路径: .build/release/MouseRecorder"
echo ""
echo "运行方式:"
echo "  .build/release/MouseRecorder"
echo ""
echo "⚠️  首次运行需要授予辅助功能权限："
echo "  系统设置 > 隐私与安全性 > 辅助功能 > 添加 MouseRecorder"

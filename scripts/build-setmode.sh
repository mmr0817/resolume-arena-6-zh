#!/bin/bash
# 编译显示器缩放小工具（仅 macOS 需要，产物不入库）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v swiftc >/dev/null 2>&1 || { echo "需要 Xcode Command Line Tools（swiftc）"; exit 1; }
swiftc -O -o "$ROOT/macos/tools/setmode" "$ROOT/macos/tools/setmode.swift"
echo "✓ 已生成 macos/tools/setmode"

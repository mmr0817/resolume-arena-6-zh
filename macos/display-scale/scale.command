#!/bin/bash
# 界面放大工具（macOS）
#
# Resolume 6 的界面字号是写死在程序里的（无字号/缩放设置），
# 所以放大 UI 的唯一办法是把显示器切到更低的缩放分辨率，整屏一起变大。
#
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"

# 找 setmode（仓库内 / 打包后 / DMG 内三种位置都兼容）
BIN=""
for c in "$HERE/tools/setmode" "$HERE/../tools/setmode" "$HERE/工具/setmode" "$HERE/setmode"; do
  [ -x "$c" ] && BIN="$c" && break
done
if [ -z "$BIN" ]; then
  SRC=""
  for c in "$HERE/tools/setmode.swift" "$HERE/../tools/setmode.swift" "$HERE/setmode.swift"; do
    [ -f "$c" ] && SRC="$c" && break
  done
  if [ -n "$SRC" ] && command -v swiftc >/dev/null 2>&1; then
    echo "→ 首次运行，正在编译 setmode..."
    swiftc -O -o "$HERE/setmode" "$SRC" && BIN="$HERE/setmode"
  fi
fi
if [ -z "$BIN" ]; then
  echo "✗ 找不到 setmode 工具，仓库里可用 scripts/build-setmode.sh 生成。"
  read -r -p "按回车键退出..." _
  exit 1
fi

echo "=============================================="
echo " 画面缩放（所有程序一起变大，可随时还原）"
echo "=============================================="
echo " 1) 2048 × 1152   放大 1.25 倍（推荐）"
echo " 2) 1920 × 1080   放大 1.33 倍"
echo " 3) 2560 × 1440   恢复原始分辨率"
echo " 其他) 退出"
echo
read -r -p "请选择 [1/2/3]: " choice

case "$choice" in
  1) "$BIN" 2048 1152 ;;
  2) "$BIN" 1920 1080 ;;
  3) "$BIN" 2560 1440 ;;
  *) echo "已取消"; exit 0 ;;
esac

echo
echo "✓ 完成。Resolume 若没自动重排，重启一次即可。"
read -r -p "按回车键退出..." _

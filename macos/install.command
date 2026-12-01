#!/bin/bash
# Resolume Arena 6 简体中文汉化 —— macOS 安装脚本
#
# 用法：
#   ./install.command                 自动定位 /Applications/Resolume Arena 6
#   ./install.command "/Volumes/X/Resolume Arena 6"   指定程序目录
#   ./install.command --no-help       不替换底部帮助面板
#
set -u
set +m

HERE="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$HERE/translations/gui/zh-CN.txt" ]; then
  ROOT="$HERE"
elif [ -f "$HERE/../translations/gui/zh-CN.txt" ]; then
  ROOT="$(cd "$HERE/.." && pwd)"
else
  echo "✗ 找不到 translations 目录，请完整解压后再运行。"
  read -r -p "按回车键退出..." _
  exit 1
fi

APP="/Applications/Resolume Arena 6"
NO_HELP=0
for arg in "$@"; do
  case "$arg" in
    --no-help) NO_HELP=1 ;;
    *) APP="$arg" ;;
  esac
done

GUI="$APP/docs/gui"
HELP="$APP/docs/help"
BAK="$HOME/Library/Application Support/ResolumeZhBackup"

echo "=============================================="
echo " Resolume Arena 6 简体中文汉化（macOS）"
echo " 程序目录：$APP"
echo "=============================================="

if [ ! -d "$GUI" ]; then
  echo "✗ 没有找到 $GUI"
  echo "  请确认 Resolume Arena 6 安装在此，或把程序路径作为参数传入。"
  read -r -p "按回车键退出..." _
  exit 1
fi

# ---- 退出 Resolume（有的设置下会弹确认框，最多等 8 秒后强退）----
echo "→ 正在退出 Resolume（如正在运行）..."
osascript -e 'tell application "Arena" to quit' >/dev/null 2>&1 &
OSA_PID=$!
for _ in $(seq 8); do
  pgrep -f "Arena.app/Contents/MacOS/Arena" >/dev/null || break
  sleep 1
done
kill "$OSA_PID" >/dev/null 2>&1
wait "$OSA_PID" 2>/dev/null
pkill -f "Arena.app/Contents/MacOS/Arena" >/dev/null 2>&1
sleep 1

# ---- 备份原始文件（只备份一次，且不会把已汉化的内容当原始文件）----
mkdir -p "$BAK/gui" "$BAK/help"
if [ ! -f "$BAK/gui/English.txt" ]; then
  if grep -q "载入合成" "$GUI/English.txt" 2>/dev/null; then
    echo "! 检测到已安装过汉化，跳过备份（如需重装备份请先运行 uninstall.command）"
  else
    echo "→ 备份原始语言文件到：$BAK"
    cp "$GUI/English.txt"  "$BAK/gui/English.txt"
    [ -f "$GUI/简体字.txt" ]  && cp "$GUI/简体字.txt"  "$BAK/gui/简体字.txt"
    [ -f "$HELP/English.xml" ] && cp "$HELP/English.xml" "$BAK/help/English.xml"
  fi
fi

# ---- 安装 ----
echo "→ 安装界面汉化文件..."
if ! cp "$ROOT/translations/gui/zh-CN.txt" "$GUI/English.txt" 2>/dev/null; then
  echo "✗ 没有写入权限。请在终端执行：sudo \"$0\" \"$APP\""
  read -r -p "按回车键退出..." _
  exit 1
fi
# 语言菜单里的「简体字」也换成同一份译文（不影响启动时的默认语言）
cp "$ROOT/translations/gui/zh-CN.txt" "$GUI/简体字.txt" 2>/dev/null

if [ "$NO_HELP" -eq 0 ] && [ -f "$ROOT/translations/help/zh-CN.xml" ]; then
  echo "→ 安装帮助面板中文内容..."
  cp "$ROOT/translations/help/zh-CN.xml" "$HELP/English.xml" 2>/dev/null
fi

echo
echo "✓ 汉化完成！重新打开 Resolume Arena 6 即为中文界面。"
echo
echo "  提示："
echo "  · 菜单栏「视图 → 语言」仍显示 English，这是正常的。"
echo "  · 恢复英文：运行 uninstall.command。"
echo "  · 备份位置：$BAK"
echo
read -r -p "按回车键退出..." _

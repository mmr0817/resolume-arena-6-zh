#!/bin/bash
# Resolume Arena 6 简体中文汉化 —— macOS 恢复英文
#
# 用法：./uninstall.command ["/Applications/Resolume Arena 6"]
#
set -u
set +m

HERE="$(cd "$(dirname "$0")" && pwd)"
APP="/Applications/Resolume Arena 6"
[ $# -ge 1 ] && APP="$1"

GUI="$APP/docs/gui"
HELP="$APP/docs/help"
BAK="$HOME/Library/Application Support/ResolumeZhBackup"

echo "=============================================="
echo " Resolume Arena 6 恢复英文界面"
echo " 程序目录：$APP"
echo "=============================================="

if [ ! -f "$BAK/gui/English.txt" ]; then
  echo "✗ 没有找到备份：$BAK/gui/English.txt"
  echo "  可用 Resolume 安装包重新安装程序来恢复。"
  read -r -p "按回车键退出..." _
  exit 1
fi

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

echo "→ 还原语言文件..."
if ! cp "$BAK/gui/English.txt" "$GUI/English.txt" 2>/dev/null; then
  echo "✗ 没有写入权限。请在终端执行：sudo \"$0\" \"$APP\""
  read -r -p "按回车键退出..." _
  exit 1
fi
[ -f "$BAK/gui/简体字.txt" ]  && cp "$BAK/gui/简体字.txt"  "$GUI/简体字.txt"  2>/dev/null
[ -f "$BAK/help/English.xml" ] && cp "$BAK/help/English.xml" "$HELP/English.xml" 2>/dev/null

echo
echo "✓ 已恢复英文界面，重新打开 Resolume Arena 6 即可。"
echo
read -r -p "按回车键退出..." _

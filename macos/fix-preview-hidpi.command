#!/bin/bash
# 修复 Resolume Arena 6 在 Retina / HiDPI 屏上「预览/输出监视器只显示左下角 1/4」的问题
#
# 原理：Arena 6 的 OpenGL viewport 用了 backing scale（2×），但离屏缓冲按点（1×）分配，
#       结果整幅画面只画进左下 1/4。把程序的 NSHighResolutionCapable 关掉，
#       让它在 1× 下渲染，再由系统放大显示，显示比例就对了（代价：界面略软）。
#
# 用法：
#   ./fix-preview-hidpi.command           关闭 HiDPI（修复预览）
#   ./fix-preview-hidpi.command --restore 恢复系统默认（Retina 高清）
#
set -u
set +m

APP="/Applications/Resolume Arena 6"
PL="$APP/Arena.app/Contents/Info.plist"
[ $# -ge 1 ] && [ "$1" != "--restore" ] && APP="$1" && PL="$APP/Arena.app/Contents/Info.plist"

if [ ! -f "$PL" ]; then
  echo "✗ 找不到 $PL"
  read -r -p "按回车键退出..." _
  exit 1
fi

VALUE="false"
LABEL="关闭 HiDPI（1× 渲染，修复预览/输出四分屏）"
if [ "${1:-}" = "--restore" ]; then
  VALUE="true"
  LABEL="恢复 HiDPI（Retina 高清）"
fi

echo "=============================================="
echo " Resolume Arena 6 显示模式修复"
echo " $LABEL"
echo "=============================================="

echo "→ 退出 Resolume..."
osascript -e 'tell application "Arena" to quit' >/dev/null 2>&1 &
OSA=$!
for _ in $(seq 8); do pgrep -f "Arena.app/Contents/MacOS/Arena" >/dev/null || break; sleep 1; done
kill "$OSA" >/dev/null 2>&1; wait "$OSA" 2>/dev/null
pkill -f "Arena.app/Contents/MacOS/Arena" >/dev/null 2>&1
sleep 1

if ! /usr/libexec/PlistBuddy -c "Set :NSHighResolutionCapable $VALUE" "$PL" 2>/dev/null; then
  echo "✗ 写入失败，请在终端执行：sudo \"$0\" ${1:-}"
  read -r -p "按回车键退出..." _
  exit 1
fi

echo "→ NSHighResolutionCapable = $VALUE"
open -a "$APP" 2>/dev/null
echo
echo "✓ 完成，Resolume 已重新打开。"
echo "  · 预览/输出监视器应恢复整幅显示；"
echo "  · 界面会比之前略软（因为按 1× 渲染再放大），属正常现象；"
echo "  · 想恢复 Retina 高清：运行 $0 --restore"
echo
read -r -p "按回车键退出..." _

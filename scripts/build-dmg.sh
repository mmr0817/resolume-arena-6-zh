#!/bin/bash
# 生成 macOS 发行版 DMG（产物不入库）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
STAGE="$DIST/dmg-stage"
NAME="ResolumeArena6-zh-CN"
VOLNAME="Resolume汉化包"

rm -rf "$STAGE" "$DIST/$NAME.dmg"
mkdir -p "$STAGE/工具"

cp "$ROOT/macos/install.command"            "$STAGE/安装汉化.command"
cp "$ROOT/macos/uninstall.command"          "$STAGE/恢复英文.command"
cp "$ROOT/macos/display-scale/scale.command" "$STAGE/界面放大.command"
cp "$ROOT/macos/fix-preview-hidpi.command"   "$STAGE/修复预览-低分辨率.command"
cp "$ROOT/docs/使用说明.md"                  "$STAGE/使用说明.md"
cp "$ROOT/docs/images/preview.png"          "$STAGE/预览.png"
cp -R "$ROOT/translations"                  "$STAGE/translations"

if [ ! -x "$ROOT/macos/tools/setmode" ]; then
  echo "→ 编译 setmode..."
  "$ROOT/scripts/build-setmode.sh"
fi
cp "$ROOT/macos/tools/setmode" "$STAGE/工具/setmode"

chmod +x "$STAGE"/*.command "$STAGE/工具/setmode"

hdiutil create -volname "$VOLNAME" -srcfolder "$STAGE" -ov -fs HFS+ \
  -format UDZO -imagekey zlib-level=9 "$DIST/$NAME.dmg" >/dev/null
echo "✓ dist/$NAME.dmg"

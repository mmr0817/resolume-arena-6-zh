#!/bin/bash
# 生成 Windows 发行版 zip（产物不入库）
# 用 python3 打包，确保中文文件名写入 UTF-8 标志位，避免 Windows 解压乱码
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
NAME="ResolumeArena6-zh-CN-Windows"
STAGE="$DIST/win-stage/$NAME"

rm -rf "$DIST/win-stage" "$DIST/$NAME.zip"
mkdir -p "$STAGE/scripts"

cp "$ROOT/windows/安装汉化.bat" "$ROOT/windows/恢复英文.bat" "$STAGE/"
cp "$ROOT/windows/scripts/install.ps1" "$ROOT/windows/scripts/uninstall.ps1" "$STAGE/scripts/"
cp "$ROOT/docs/使用说明.md" "$STAGE/"
cp -R "$ROOT/translations" "$STAGE/translations"

python3 - "$STAGE" "$DIST/$NAME.zip" <<'PY'
import os, sys, zipfile

src, out = sys.argv[1], sys.argv[2]
base = os.path.basename(src)
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk(src):
        for name in files:
            full = os.path.join(root, name)
            rel = os.path.join(base, os.path.relpath(full, src))
            z.write(full, rel)          # 非 ASCII 名会自动写入 UTF-8 标志位
print("zipped", out)
PY

echo "✓ dist/$NAME.zip"

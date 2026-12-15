#!/usr/bin/env bash
# 打包成可直接自签/TrollStore 安装的 .tipa
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$ROOT/build/tipa"
APP="$STAGE/Payload/WUIYNLCHEAT.app"
rm -rf "$STAGE"; mkdir -p "$APP"
cp -a "$ROOT/.theos/obj/arm64/WUIYNLCHEAT.app/." "$APP/" 2>/dev/null || \
  { echo "先执行 make"; exit 1; }
find "$APP" -name "*.o" -delete
OUT="$ROOT/build/WUIYNLCHEAT_$(date +%Y%m%d).tipa"
( cd "$STAGE" && zip -qry "$OUT" Payload )
echo "tipa -> $OUT ($(du -h "$OUT" | cut -f1))"

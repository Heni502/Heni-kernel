#!/usr/bin/env bash
# 把 Remote/*.c 编译成 4 段 16KB 的位置无关 ARM64 代码，供 -sectcreate 注入
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/remote"
CLANG="${CLANG:-$(command -v clang || echo /usr/lib/llvm-15/bin/clang)}"
OBJCOPY="${OBJCOPY:-$(command -v llvm-objcopy || command -v objcopy)}"
pyextract() { python3 "$ROOT/scripts/extract_section.py" "$@"; }
mkdir -p "$OUT"

build_one() {
  local name="$1" sect="__TEXT,$2" src="$ROOT/Remote/$3"
  local obj="$OUT/$name.o" bin="$OUT/$name.bin"
  "$CLANG" -target arm64-apple-ios15.0 -arch arm64 -c -O2 -fPIC \
      -fno-stack-protector -fno-asynchronous-unwind-tables \
      -nostdlib -ffreestanding -I"$ROOT/Remote" \
      -o "$obj" "$src"
  if ! pyextract "$obj" "__text" "$bin" 0x4000 2>/dev/null; then
    "$OBJCOPY" -O binary --only-section="$sect" "$obj" "$bin" 2>/dev/null || true
  fi
  # 补零到 0x4000，源头段长固定
  local size; size=$(stat -c%s "$bin")
  if [ "$size" -lt 16384 ]; then
    truncate -s 16384 "$bin"
  elif [ "$size" -gt 16384 ]; then
    echo "!! $name 超过 0x4000 ($size bytes)"; exit 1
  fi
  printf "  %-12s %6s bytes\n" "$name" "$size"
}

echo "== building remote payloads =="
build_one autofire    "__autofire"     remote_autofire.c
build_one ghost       "__ghost"        remote_ghost.c
build_one playermodes "__playermodes"  remote_playermodes.c
build_one silent      "__silent"       remote_silent.c
echo "== done: $OUT =="

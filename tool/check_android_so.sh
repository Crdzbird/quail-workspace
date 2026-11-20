#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Checks every libquail.so in an APK: 16 KB LOAD alignment, only qr_* exports,
# libm.so among the needed libraries (zxing-cpp calls atan2) and, when a build
# kind is given, the size budget of ADR 0011.
# Usage: tool/check_android_so.sh <app.apk> <llvm-readelf> <llvm-nm> [reader|generator]
set -euo pipefail
apk="$1"; readelf="$2"; nm="$3"; kind="${4:-}"
budget() {
  case "$kind:$1" in
    reader:arm64-v8a) echo 917504 ;;
    reader:armeabi-v7a) echo 786432 ;;
    reader:x86_64) echo 983040 ;;
    generator:arm64-v8a) echo 229376 ;;
    generator:armeabi-v7a) echo 212992 ;;
    generator:x86_64) echo 245760 ;;
    *) echo 0 ;;
  esac
}
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
unzip -q "$apk" 'lib/*/libquail.so' -d "$work"
status=0
for so in "$work"/lib/*/libquail.so; do
  abi="$(basename "$(dirname "$so")")"
  size="$(wc -c < "$so" | tr -d ' ')"
  limit="$(budget "$abi")"
  bad_align="$("$readelf" -lW "$so" | awk '/LOAD/ && $NF != "0x4000" {print $NF}')"
  extra="$("$nm" -D --defined-only "$so" | awk '{print $3}' | grep -v '^qr_' || true)"
  libm="$("$readelf" -dW "$so" | grep -c 'NEEDED.*\[libm\.so\]' || true)"
  over=0
  if [ "$limit" -gt 0 ] && [ "$size" -gt "$limit" ]; then over=1; fi
  echo "$abi size=$size budget=${limit:-none} align_ok=$([ -z "$bad_align" ] && echo yes || echo no) libm=$libm"
  if [ -n "$bad_align" ] || [ -n "$extra" ] || [ "$libm" != "1" ] || [ "$over" = 1 ]; then
    echo "  bad alignment: ${bad_align:-none}; extra exports: ${extra:-none}; over budget: $over"
    if [ "$over" = 1 ]; then
      echo "  largest sections:"
      "$readelf" -SW "$so" | sed -n 's/^ *\[ *[0-9]*\] *//p' |
        while read -r name _ _ _ hex _; do
          case "$name" in .*) echo "$((16#$hex)) $name" ;; esac
        done | sort -rn | head -8 | sed 's/^/    /'
    fi
    status=1
  fi
done
exit "$status"

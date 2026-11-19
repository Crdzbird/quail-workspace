#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Checks every libquail.so in an APK: 16 KB LOAD alignment, only qr_* exports
# and libm.so among the needed libraries (zxing-cpp calls atan2).
# Usage: tool/check_android_so.sh <app.apk> <llvm-readelf> <llvm-nm>
set -euo pipefail
apk="$1"; readelf="$2"; nm="$3"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
unzip -q "$apk" 'lib/*/libquail.so' -d "$work"
status=0
for so in "$work"/lib/*/libquail.so; do
  abi="$(basename "$(dirname "$so")")"
  bad_align="$("$readelf" -lW "$so" | awk '/LOAD/ && $NF != "0x4000" {print $NF}')"
  extra="$("$nm" -D --defined-only "$so" | awk '{print $3}' | grep -v '^qr_' || true)"
  libm="$("$readelf" -dW "$so" | grep -c 'NEEDED.*\[libm\.so\]' || true)"
  echo "$abi size=$(wc -c < "$so") align_ok=$([ -z "$bad_align" ] && echo yes || echo no) libm=$libm"
  if [ -n "$bad_align" ] || [ -n "$extra" ] || [ "$libm" != "1" ]; then
    echo "  bad alignment: ${bad_align:-none}; extra exports: ${extra:-none}"
    status=1
  fi
done
exit "$status"

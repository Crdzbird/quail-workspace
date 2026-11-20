#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Builds the quail core and the vendored zxing-cpp QR reader to WASM.
# Usage: tool/build_wasm.sh [out_dir]   (default: quail_web/assets)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/quail_web/assets}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

pkg="$root/quail"
zx="$pkg/third_party/zxing-cpp"
sources=()
while IFS= read -r line; do sources+=("$line"); done < <(python3 -I - "$zx/quail_sources.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
for f in d["common"] + d["formats"]["qrcode"]:
    print(f)
PY
)

common=(-Os -fvisibility=hidden -ffunction-sections -fdata-sections -fwasm-exceptions
  -DZXING_INTERNAL -DQUAIL_WITH_READER=1 -DNDEBUG
  -I"$pkg/src/c_api" -I"$zx/quail" -I"$zx/src")

cpp=()
for f in "${sources[@]}"; do
  case "$f" in
    */libzueci/zueci.c) emcc "${common[@]}" -std=c11 -DQUAIL_ZUECI_NO_CJK \
        -I"$zx/src/libzueci" -c "$pkg/src/zueci/zueci_quail.c" -o "$work/zueci.o" ;;
    *.c) emcc "${common[@]}" -std=c11 -c "$zx/src/$f" -o "$work/$(basename "$f").o" ;;
    Utf.cpp) em++ "${common[@]}" -std=c++20 -fno-rtti \
        -DEscapeNonGraphical=QuailUnusedEscapeNonGraphical \
        -c "$zx/src/$f" -o "$work/Utf.o" ;;
    *) cpp+=("$zx/src/$f") ;;
  esac
done

mkdir -p "$out"
em++ "${common[@]}" -std=c++20 -fno-rtti \
  "$pkg/src/c_api/quail_abi.cpp" "${cpp[@]}" "$zx/quail/escape_non_graphical.cpp" \
  "$work"/*.o \
  -sMODULARIZE=1 -sEXPORT_NAME=createQuailModule \
  -sENVIRONMENT=web,worker -sALLOW_MEMORY_GROWTH=1 \
  -sDYNAMIC_EXECUTION=0 -sTEXTDECODER=1 \
  -sEXPORTED_FUNCTIONS=_qr_abi_version,_qr_has_reader,_qr_spike_decode_gray8,_malloc,_free \
  -sEXPORTED_RUNTIME_METHODS=HEAPU8,HEAP32 \
  -o "$out/quail.js"

ls -l "$out/quail.js" "$out/quail.wasm"

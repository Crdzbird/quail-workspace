#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Builds the quail core (generator, analyzer and reader) and the vendored
# zxing-cpp QR reader to WASM, exporting every function of quail.h (ADR 0023).
# Usage: tool/build_wasm.sh [out_dir]   (default: quail_web/assets)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=versions.env
source "$root/tool/versions.env"
found="$(emcc -dumpversion)"
if [ "${found%%.*}" != "${EMSCRIPTEN_VERSION%%.*}" ]; then
  echo "Emscripten $found found, $EMSCRIPTEN_VERSION needed (tool/versions.env)"
  exit 1
fi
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

common=(-Os -flto -fvisibility=hidden -ffunction-sections -fdata-sections -fwasm-exceptions
  -DZXING_INTERNAL -DQUAIL_WITH_READER=1 -DNDEBUG
  -I"$pkg/src/c_api" -I"$zx/quail" -I"$zx/src")

cpp=()
for f in "${sources[@]}"; do
  case "$f" in
    */libzueci/zueci.c) emcc "${common[@]}" -std=c11 -DQUAIL_ZUECI_NO_CJK \
        -I"$zx/src/libzueci" -c "$pkg/src/zueci/zueci_quail.c" -o "$work/zueci.o" ;;
    *.c) emcc "${common[@]}" -std=c11 -c "$zx/src/$f" -o "$work/$(basename "$f").o" ;;
    *) cpp+=("$zx/src/$f") ;;
  esac
done

core=()
for dir in c_api encoder roles geometry raster export solver analyzer reader; do
  for f in "$pkg/src/$dir"/*.cpp; do core+=("$f"); done
done

exports="$(grep -oE 'QR_API[^;(]*\b(qr_[a-z0-9_]+)\(' "$pkg/src/c_api/quail.h" \
  | grep -oE 'qr_[a-z0-9_]+' | sed 's/^/_/' | sort -u | tr '\n' ',')_malloc,_free"

mkdir -p "$out"
em++ "${common[@]}" -std=c++20 -fno-rtti -I"$pkg/src" \
  "${core[@]}" "${cpp[@]}" \
  "$work"/*.o \
  -sMODULARIZE=1 -sEXPORT_NAME=createQuailModule \
  -sENVIRONMENT=web,worker -sALLOW_MEMORY_GROWTH=1 \
  -sDYNAMIC_EXECUTION=0 -sTEXTDECODER=1 \
  -sEXPORTED_FUNCTIONS="$exports" \
  -sEXPORTED_RUNTIME_METHODS=HEAPU8,HEAP32,HEAPU32,HEAPF64 \
  -o "$out/quail.js"

if [ "$out" != "$root/quail_web/assets" ]; then
  cp "$root/quail_web/assets/quail_reader_worker.js" "$out/"
fi
ls -l "$out/quail.js" "$out/quail.wasm" "$out/quail_reader_worker.js"

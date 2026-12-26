#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# quail's pipeline. There is no hosted CI: a change is green when this
# passes on the machine that made it.
#
# Usage: tool/verify.sh [stage...]   (default: lint native dart flutter web)
#   lint       format and static analysis of Dart and C++, vendor checks
#   native     C++ tests and struct layouts
#   sanitize   C++ tests with ASan and UBSan, 30 s of every fuzzer
#   dart       quail and quail_cli on the VM
#   flutter    every Flutter package and app
#   web        WASM build, size budget, quail in Chrome (js and wasm), web apps
#   android    release APK with and without the reader: alignment, exports, size
#   apple      iOS device, iOS simulator and macOS builds
#   device     the gallery's integration tests on QUAIL_DEVICE, the id of a
#              simulator, emulator or phone as `flutter devices` lists it
#   all        everything above but device
#
# Set LLVM_BIN, ANDROID_HOME or QUAIL_BUILD to override the defaults.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
# shellcheck source=versions.env
source tool/versions.env

llvm="${LLVM_BIN:-/opt/homebrew/opt/llvm/bin}"
sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
work="${QUAIL_BUILD:-$root/build}"
zxing=quail/third_party/zxing-cpp
dart_packages=(quail quail_trust quail_cli)
flutter_packages=(quail_web quail_flutter quail_camera quail_extension quail_gallery)

step() { printf '\n== %s\n' "$*"; }
inside() { (cd "$1" && shift && "$@"); }

check_version() {
  [ "$2" = "$3" ] || echo "note: $1 is $2, pinned $3 (tool/versions.env)"
}

setup() {
  step "packages"
  check_version Flutter "$(flutter --version --machine |
    python3 -I -c 'import json, sys; print(json.load(sys.stdin)["frameworkVersion"])')" \
    "$FLUTTER_VERSION"
  for p in "${dart_packages[@]}"; do inside "$p" dart pub get >/dev/null; done
  for p in "${flutter_packages[@]}"; do inside "$p" flutter pub get >/dev/null; done
}

lint() {
  step "Dart format and analysis"
  for p in "${dart_packages[@]}" "${flutter_packages[@]}"; do
    git ls-files -co --exclude-standard "$p/*.dart" |
      while read -r f; do [ -f "$f" ] && echo "$f"; done |
      xargs dart format --output=none --set-exit-if-changed
  done
  for p in "${dart_packages[@]}"; do inside "$p" dart analyze --fatal-infos; done
  for p in "${flutter_packages[@]}"; do inside "$p" flutter analyze --no-pub; done
  step "clang-format and clang-tidy"
  "$llvm/clang-format" --dry-run --Werror quail/src/*/*.{h,cpp} \
    quail/native_test/*/*.{h,cpp}
  local tidy_flags=(-std=c++20 -x c++ -DZXING_INTERNAL -Iquail/src
    -Iquail/src/c_api -I$zxing/quail -I$zxing/src)
  if [ "$(uname)" = Darwin ]; then
    tidy_flags+=(-isysroot "$(xcrun --show-sdk-path)")
  fi
  for reader in 0 1; do
    printf '%s\n' quail/src/*/*.cpp | grep -v '^quail/src/zueci/' |
      xargs -P "$(getconf _NPROCESSORS_ONLN)" -I{} "$llvm/clang-tidy" --quiet {} -- \
        "${tidy_flags[@]}" -DQUAIL_WITH_READER=$reader
  done
  step "vendored and generated sources"
  tool/check_zxing_vendor.sh
  python3 -I tool/zueci_quail.py --check
  inside quail python3 -I tool/check_tables.py
}

native() {
  step "native tests"
  cmake -S quail/native_test -B "$work/native" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build "$work/native"
  ctest --test-dir "$work/native" -j "$(getconf _NPROCESSORS_ONLN)" \
    --output-on-failure | tail -5
  "$work/native/layout_dump" | diff - quail/test/fixtures/layout/c_layout_64.json
}

sanitize() {
  step "native tests with ASan and UBSan"
  CC="$llvm/clang" CXX="$llvm/clang++" cmake -S quail/native_test \
    -B "$work/sanitize" -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DQUAIL_SANITIZE=ON -DQUAIL_FUZZ=ON >/dev/null
  cmake --build "$work/sanitize"
  QUAIL_ITERATIONS=500 ctest --test-dir "$work/sanitize" \
    -j "$(getconf _NPROCESSORS_ONLN)" --output-on-failure | tail -5
  for fuzzer in "$work"/sanitize/*_fuzzer; do
    step "fuzz $(basename "$fuzzer")"
    mkdir -p "$work/corpus/$(basename "$fuzzer")"
    "$fuzzer" -max_total_time=30 -max_len=4096 -print_final_stats=1 \
      -artifact_prefix="$work/" "$work/corpus/$(basename "$fuzzer")" 2>&1 | grep -E 'ERROR|stat::number'
  done
}

dart_tests() {
  step "Dart tests on the VM"
  for p in "${dart_packages[@]}"; do
    if [ -d "$p/test" ]; then inside "$p" dart test; fi
  done
}

flutter_tests() {
  step "Flutter tests"
  for p in "${flutter_packages[@]}"; do
    if [ "$p" = quail_web ]; then continue; fi
    if [ -d "$p/test" ]; then inside "$p" flutter test --no-pub; fi
  done
}

web() {
  step "WASM"
  tool/build_wasm.sh
  tool/build_wasm.sh quail/test/web_assets
  if grep -q "TextEncoder" quail_web/assets/quail.js ||
    grep -qE "eval\(|new Function" quail_web/assets/quail*.js; then
    echo "the glue uses TextEncoder or eval"
    return 1
  fi
  local size gz
  size="$(wc -c < quail_web/assets/quail.wasm)"
  gz="$(gzip -9 -c quail_web/assets/quail.wasm | wc -c)"
  echo "quail.wasm: $((size)) bytes, $((gz)) with gzip -9"
  if [ "$size" -gt 522660 ] || [ "$gz" -gt 278724 ]; then
    echo "quail.wasm is over the ADR 0011 budget"
    return 1
  fi
  em++ -std=c++20 -Iquail/src quail/native_test/tools/layout_dump.cpp \
    -o "$work/layout.js"
  node "$work/layout.js" |
    diff - quail/test/fixtures/layout/c_layout_wasm32.json
  step "quail in Chrome"
  inside quail dart test -p chrome
  inside quail dart test -p chrome -c dart2wasm
  step "quail_web in Chrome"
  inside quail_web flutter test --no-pub --platform chrome
  step "quail_element in Chrome"
  quail_element/tool/test_element.sh
  step "web apps"
  inside quail_gallery flutter build web --release
  inside quail_gallery flutter build web --release --wasm
  quail_extension/tool/build_extension.sh
}

check_apk() {
  local bin
  bin="$(ls -d "$sdk/ndk/$NDK_VERSION"/toolchains/llvm/prebuilt/*/bin)"
  tool/check_android_so.sh \
    quail_gallery/build/app/outputs/flutter-apk/app-release.apk \
    "$bin/llvm-readelf" "$bin/llvm-nm" "$1"
}

android() {
  [ -f quail_web/assets/quail.wasm ] || tool/build_wasm.sh
  cp quail_gallery/pubspec.yaml "$work/pubspec.keep"
  trap 'cp "$work/pubspec.keep" quail_gallery/pubspec.yaml' EXIT
  step "Android release with the reader, default formats"
  sed -i.bak 's/^      formats: .*/      formats: []/' quail_gallery/pubspec.yaml
  rm quail_gallery/pubspec.yaml.bak
  inside quail_gallery flutter build apk --release
  check_apk reader
  step "Android release without the reader"
  sed -i.bak 's/^      formats: .*/      reader: false/' quail_gallery/pubspec.yaml
  rm quail_gallery/pubspec.yaml.bak
  grep -q '^      reader: false' quail_gallery/pubspec.yaml
  inside quail_gallery flutter build apk --release
  cp "$work/pubspec.keep" quail_gallery/pubspec.yaml
  trap - EXIT
  check_apk generator
}

apple() {
  [ -f quail_web/assets/quail.wasm ] || tool/build_wasm.sh
  step "iOS and macOS"
  inside quail_gallery flutter build ios --release --no-codesign
  inside quail_gallery flutter build ios --simulator --debug
  inside quail_gallery flutter build macos --release
}

device() {
  step "integration tests on ${QUAIL_DEVICE:?set QUAIL_DEVICE to a device id}"
  for t in reader_bench motion_render logo_render; do
    inside quail_gallery flutter test "integration_test/${t}_test.dart" \
      -d "$QUAIL_DEVICE"
  done
  if xcrun simctl list devices 2>/dev/null | grep -q "$QUAIL_DEVICE"; then
    inside quail_gallery flutter test integration_test/motion_perf_test.dart \
      -d "$QUAIL_DEVICE"
    return
  fi
  inside quail_gallery flutter drive --profile --no-dds \
    --driver=test_driver/perf_driver.dart \
    --target=integration_test/motion_perf_test.dart -d "$QUAIL_DEVICE"
}

mkdir -p "$work"
[ $# -gt 0 ] || set -- lint native dart flutter web
[ "$1" != all ] || set -- lint native sanitize dart flutter web android apple
setup
for stage in "$@"; do
  case "$stage" in
    lint | native | sanitize | web | android | apple | device) "$stage" ;;
    dart) dart_tests ;;
    flutter) flutter_tests ;;
    *) echo "unknown stage $stage"; exit 2 ;;
  esac
done
printf '\nverify passed: %s\n' "$*"

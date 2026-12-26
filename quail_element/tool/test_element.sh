#!/bin/sh
# Checks quail_element in headless Chrome (ADR 0061): the layouts match the
# Dart descriptions, and the element and the API both render SVG.
# Usage: quail_element/tool/test_element.sh
set -eu
cd "$(dirname "$0")/.."
layouts="$(mktemp)"
(cd ../quail && dart run tool/element_layouts.dart) > "$layouts"
diff -q "$layouts" src/layouts.js >/dev/null ||
  { echo "src/layouts.js is out of date: run tool/build_element.sh"; exit 1; }
tool/build_element.sh
work="$(mktemp -d)"
cp src/*.js src/quail.wasm test/element_test.html "$work/"
chrome="${CHROME_EXECUTABLE:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[ -x "$chrome" ] || chrome="$(command -v google-chrome || command -v chromium)"
port=8792
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$work" \
  >/dev/null 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
sleep 1
"$chrome" --headless=new --disable-gpu --virtual-time-budget=15000 \
  --dump-dom "http://127.0.0.1:$port/element_test.html" 2>/dev/null > "$work/dom.html"
count="$(grep -o '&lt;svg xmlns' "$work/dom.html" | wc -l | tr -d ' ')"
[ "$count" = 2 ] || { echo "expected 2 SVGs, found $count"; exit 1; }
echo "quail_element renders in Chrome"

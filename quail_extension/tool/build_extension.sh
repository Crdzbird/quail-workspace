#!/bin/sh
# Builds the browser extension (ADR 0027) into build/web: a Flutter web
# app without dynamic code (--csp) and with CanvasKit bundled
# (--no-web-resources-cdn), then removes the renderer builds, debug
# symbols and service worker an extension page never loads.
# Usage: tool/build_extension.sh
set -eu
cd "$(dirname "$0")/.."
flutter build web --release --csp --no-web-resources-cdn
out=build/web
rm -rf "$out/canvaskit/chromium" "$out/canvaskit/webparagraph" \
  "$out"/canvaskit/skwasm* "$out"/canvaskit/wimp* \
  "$out"/canvaskit/*.symbols "$out/flutter_service_worker.js" "$out"/*.map
du -sh "$out"
echo "Load $out as an unpacked extension (see README.md)."

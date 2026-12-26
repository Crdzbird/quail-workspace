#!/bin/sh
# Builds quail_element (ADR 0061): regenerates the struct layouts from the
# Dart descriptions and copies the WebAssembly core next to the modules.
# Usage: quail_element/tool/build_element.sh
set -eu
cd "$(dirname "$0")/../.."
[ -f quail_web/assets/quail.wasm ] || tool/build_wasm.sh
(cd quail && dart run tool/element_layouts.dart) > quail_element/src/layouts.js
cp quail_web/assets/quail.js quail_web/assets/quail.wasm quail_element/src/

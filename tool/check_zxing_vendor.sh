#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Verifies the vendored zxing-cpp against upstream: commit hash, sources
# equal to upstream plus the patches in patches/, and an up-to-date
# per-format source manifest.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
vendor="$root/quail/third_party/zxing-cpp"
pin() { python3 -I -c "import json, sys; print(json.load(open(sys.argv[1]))[sys.argv[2]])" "$vendor/quail_sources.json" "$1"; }
tag="$(pin zxing_cpp)"
commit="$(pin commit)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT

git clone -q --depth 1 --branch "$tag" https://github.com/zxing-cpp/zxing-cpp.git "$work/src"
actual="$(git -C "$work/src" rev-parse HEAD)"
[ "$actual" = "$commit" ] || { echo "tag $tag is $actual, expected $commit"; exit 1; }

for patch in "$vendor"/patches/*.patch; do
  git -C "$work/src" apply --directory=core/src "$patch"
done
diff -r -x libzint "$work/src/core/src" "$vendor/src"
cmp "$work/src/LICENSE" "$vendor/LICENSE"

python3 -I "$root/tool/zxing_manifest.py" "$work/src" "$work" > "$work/manifest.json"
diff "$work/manifest.json" "$vendor/quail_sources.json"
echo "zxing-cpp vendor check passed ($tag, $commit)"

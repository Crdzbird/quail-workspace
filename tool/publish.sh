#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Checks the packages for pub.dev, or publishes one. See docs/publishing.md.
#
# Usage: tool/publish.sh            checks every package, publishes nothing
#        tool/publish.sh <package>  checks and publishes one; pub asks first
set -euo pipefail
cd "$(dirname "$0")/.."
packages=(quail quail_flutter quail_web quail_camera quail_trust)

if [ -n "$(git status --porcelain)" ]; then
  echo "commit or stash your changes first"
  exit 1
fi

version="$(sed -n 's/^version: //p' quail/pubspec.yaml)"
for p in "${packages[@]}"; do
  grep -qx "version: $version" "$p/pubspec.yaml" ||
    { echo "$p is not at $version"; exit 1; }
  grep -qx "## $version" "$p/CHANGELOG.md" ||
    { echo "$p has no changelog for $version"; exit 1; }
done

tool/build_wasm.sh

check() {
  printf '\n== %s %s\n' "$1" "$version"
  (cd "$1" && dart pub publish --dry-run)
}

if [ $# -eq 0 ]; then
  for p in "${packages[@]}"; do check "$p"; done
  printf '\nready to publish %s, in this order: %s\n' "$version" "${packages[*]}"
  exit 0
fi

case " ${packages[*]} " in
  *" $1 "*) check "$1" && cd "$1" && dart pub publish ;;
  *) echo "unknown package $1"; exit 2 ;;
esac

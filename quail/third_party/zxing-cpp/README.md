# Vendored zxing-cpp

- Upstream: https://github.com/zxing-cpp/zxing-cpp
- Tag: v3.2.2
- Commit: 16f1d281f280700abb73ea14b16f6af197a98a09
- License: Apache-2.0 (see LICENSE)

Contents: `core/src` of the upstream tag, minus `libzint`, which only the
zint writer backend uses (quail builds with `ZXING_WRITERS` off), with the
patches in `patches/` applied and nothing else changed.

Patches:

- `0001-qr-degenerate-finder-set.patch`: the QR detector gives up on a
  finder pattern set whose centres coincide. Without it `ReadBarcode` never
  returns on such an image on arm64 (found by the ADR 0029 pattern sweep;
  `ZxingPatches` in the native tests covers it). Upstream master still has
  the loop in v3.2.2: without the patch that test never ends
  (checked on 2026-12-19).

`tool/check_zxing_vendor.sh` applies the patches to the upstream tag before
comparing. Drop a patch when the pin moves to a release that fixes it.

Files added by quail:

- `quail/Version.h` replaces the CMake-generated header.
- `quail_sources.json` lists the sources per barcode format and is the only
  place that names the pinned tag and commit; the check reads them from it.
  Regenerate it
  with `python3 -I tool/zxing_manifest.py <zxing-cpp checkout> <work dir>`
  from the workspace root.

Moving to a new release:

1. Check out the new tag and replace `src/` with its `core/src` without
   `libzint`, and `LICENSE` with its own.
2. Apply `patches/` to `src/`, or drop a patch the release makes unnecessary:
   its test in `native_test/tests/zxing_patches_test.cpp` must pass without it.
3. Regenerate `quail_sources.json` as above, update the version in
   `quail/Version.h` and run `python3 -I tool/zueci_quail.py`.
4. Run `tool/check_zxing_vendor.sh` and the native tests, and compare
   `reader_eval` before and after: it must decode at least the same images.

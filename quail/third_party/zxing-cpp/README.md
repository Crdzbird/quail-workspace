# Vendored zxing-cpp

- Upstream: https://github.com/zxing-cpp/zxing-cpp
- Tag: v3.1.1
- Commit: 287c85df6f961c8efbfb5ffd736cd9457b8b890e
- License: Apache-2.0 (see LICENSE)

Contents: `core/src` of the upstream tag, copied unmodified, minus `libzint`,
which only the zint writer backend uses (quail builds with
`ZXING_WRITERS` off).

Files added by quail:

- `quail/Version.h` replaces the CMake-generated header.
- `quail/compat.h` is force-included in every C++ zxing-cpp translation unit.
  `src/librscpp/poly.h` calls `std::abs` without including `<cstdlib>`, which
  fails with the libc++ of LLVM 23; the vendored file stays unmodified.
- `quail_sources.json` lists the sources per barcode format. Regenerate it
  with `python3 -I tool/zxing_manifest.py <zxing-cpp checkout> <work dir>`
  from the workspace root.

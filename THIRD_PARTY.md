# Third-party components and pinned versions

Checked on 2026-11-19 against GitHub release tags, pub.dev and the local
toolchain. A weekly CI job that reports newer releases and security
advisories is planned for M11 and not yet in place.

## Shipped at runtime

| Component | Version | Commit | License | Where | Used by |
|---|---|---|---|---|---|
| zxing-cpp | v3.1.1 (2026-07-29) | `287c85df6f961c8efbfb5ffd736cd9457b8b890e` | Apache-2.0 | `quail/third_party/zxing-cpp` | reader only; excluded when `reader: false` |

zxing-cpp v3.2.0-rc1 (2026-11-13) is a pre-release and is not used.
`tool/check_zxing_vendor.sh` proves the vendored sources equal the upstream
tag and that the source manifest is current.

## Test-only oracles (never shipped)

| Component | Version | Commit | License | Use |
|---|---|---|---|---|
| Nayuki QR-Code-generator | v1.8.0 (2022-04-17) | `720f62bddb7226106071d4728c292cb1df519ceb` | MIT (stated in its README; no LICENSE file) | produced `quail/test/fixtures/spike_v1_m.txt` |

## Dart and Flutter packages

| Package | Constraint | Latest on 2026-11-19 | Min Dart SDK |
|---|---|---|---|
| `hooks` | ^2.2.0 | 2.2.0 | >=3.10 |
| `code_assets` | ^2.2.0 | 2.2.0 | >=3.10 |
| `native_toolchain_c` | ^0.19.6 | 0.19.6 | >=3.10 |
| `ffi` | ^2.2.0 | 2.2.0 | >=3.7 |
| `web` | ^1.1.2 | 1.1.2 | ^3.13 |
| `camera` | ^0.12.2 | 0.12.2 | ^3.12 |
| `test` (dev) | ^1.33.0 | 1.33.0 | ^3.11 |
| `very_good_analysis` (dev) | ^11.0.0 | 11.0.0 | ^3.13 |
| `material_ui` (gallery only) | ^1.1.0 | from the Flutter 3.50 template | n/a |

Evaluated and not used: `native_toolchain_cmake` 0.3.2, `native_prebuilt`
0.5.0, `prebuilt_code_assets` 0.1.2 (see ADR 0002).

## Toolchain

| Tool | Pin | Local (2026-11-19) | Note |
|---|---|---|---|
| Flutter / Dart | 3.50.0 / 3.14.0 | same | stable, 2026-11-11 |
| Emscripten | 6.0.13 | 6.0.13 | 7.0.0 released 2026-11-06, under evaluation |
| LLVM clang-format / clang-tidy | 23.1.4 | 23.1.4 (Homebrew) | 23.1.6 released 2026-11-17; CI uses the PyPI 23.1.4 wheels |
| CMake | 4.5.0 | 4.4.3 | used only by the vendor check; CI uses 4.4.5, the newest on PyPI |
| Xcode | not pinned yet | 27.2 | |
| Android NDK | chosen by Flutter | 30.0.16248370 installed | 16 KB alignment verified on every ABI |
| GoogleTest / Google Benchmark | v1.18.0 / v1.10.0 | not yet used | from M1 |
| miniz | not used | | 3.1.2 is current (2026-07-01); only if ADR 0007 puts PNG in the core |

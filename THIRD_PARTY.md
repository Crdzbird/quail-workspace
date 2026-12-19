# Third-party components and pinned versions

Checked on 2026-12-19 against GitHub release tags, pub.dev and the local
toolchain. There is no CI; newer releases and security advisories are
checked by hand.

## Shipped at runtime

| Component | Version | Commit | License | Where | Used by |
|---|---|---|---|---|---|
| zxing-cpp | v3.2.2 (2026-12-10) | `16f1d281f280700abb73ea14b16f6af197a98a09` | Apache-2.0 | `quail/third_party/zxing-cpp` | reader only; excluded when `reader: false` |
| libzueci (inside zxing-cpp) | as zxing-cpp | as above | BSD-3-Clause | `quail/src/zueci/zueci_quail.c` | reader only; a generated copy of zueci.c whose Chinese and Korean tables are left out unless `cjk_charsets: true` (ADR 0011) |

`tool/check_zxing_vendor.sh` proves the vendored sources equal the upstream
tag plus the patches in `patches/` and that the source manifest is current.
`tool/zueci_quail.py` generates `zueci_quail.c` from the vendored zueci.c
(`--check` confirms it is current).

## Test-only oracles (never shipped)

| Component | Version | Commit | License | Use |
|---|---|---|---|---|
| Nayuki QR-Code-generator | v1.8.0 (2022-04-17) | `720f62bddb7226106071d4728c292cb1df519ceb`; archive SHA-256 `2ec0a4d33d6f521c942eeaf473d42d5fe139abcfa57d2beffe10c5cf7d34ae60` | MIT (stated in its README; no LICENSE file) | C++ differential oracle in `quail/native_test`; produced `quail/test/fixtures/nayuki_v1_m.txt` |
| GoogleTest | v1.18.0 (2026-08-10) | archive SHA-256 `6e3191c1455468b3fc35a417fb565c1c5071aee1b7e7f85e30cf48a98d37d8b5` | BSD-3-Clause | C++ unit tests |
| OpenCV (opencv-python-headless) | 5.1.0.95 | PyPI wheel | Apache-2.0 | independent decoder check, run locally (`quail/tool/independent_decode.py`) |
| zxing-cpp (as decoder) | v3.2.2 | as above | Apache-2.0 | round-trip decoding in the C++ tests |
| cairosvg | 2.9.1 | PyPI | LGPL-3.0-or-later | SVG renderer in `quail/tool/render_check.py` (local only, never linked or shipped) |
| poppler `pdftoppm` | 26.09.0 (local) | n/a | GPL-2.0-or-later | PDF renderer in `render_check.py` (local, separate process) |
| Google Chrome (headless) | installed version | n/a | proprietary | second SVG renderer in `render_check.py` (local only) |
| libqrencode | v4.1.1 | archive SHA-256 in `benchmarks/native_libs/CMakeLists.txt` | LGPL-2.1-or-later | encoder comparison, fetched by CMake |
| quirc | 2026-12-08 | `92ebeb5430247769c13c7836e6855fd75b75c850` | ISC | reader comparison, fetched by CMake |
| `qr`, `zxing2`, `qr_code_vision` | 4.0.1, 0.2.4, 0.1.2 | pub.dev | BSD-3-Clause, BSD-3-Clause, Apache-2.0 | Dart comparisons in `benchmarks/` |

## Dart and Flutter packages

| Package | Constraint | Latest on 2026-12-19 |
|---|---|---|
| `hooks` | ^2.2.0 | 2.2.0 |
| `code_assets` | ^2.2.0 | 2.2.0 |
| `native_toolchain_c` | ^0.19.7 | 0.19.7 |
| `ffi` | ^2.2.0 | 2.2.0 |
| `meta` | ^1.16.0 | wide on purpose: Flutter pins one version |
| `web` | ^1.1.2 | 1.1.2 |
| `camera` | ^0.12.2 | 0.12.2 |
| `test` (dev) | ^1.34.0 | 1.34.0 |
| `very_good_analysis` (dev) | ^11.1.0 | 11.1.0 |
| `material_ui` (gallery and extension) | ^1.14.0 | 1.14.0 |

Evaluated and not used: `native_toolchain_cmake` 0.3.2, `native_prebuilt`
0.5.0, `prebuilt_code_assets` 0.1.2 (see ADR 0002).

## Toolchain

`tool/versions.env` holds the pins the scripts read.

| Tool | Pin | Note |
|---|---|---|
| Flutter / Dart | 3.50.3 / 3.14.3 | stable, 2026-12-10; packages accept Flutter 3.47 and Dart 3.13 |
| Emscripten | 7.0.5 | 2026-12-11; the build refuses another major |
| LLVM clang-format / clang-tidy | 23.1.6 | Homebrew |
| Android NDK | r28c (28.2.13676358) | Flutter's default and the size reference; the hook uses the newest installed |
| Android Gradle plugin | 9.3.3 | 9.4 needs Gradle 9.6, which Flutter 3.50 does not support yet |
| Gradle / Kotlin | 9.5.0 / 2.4.20 | the newest Flutter 3.50 supports |
| Xcode | 27.2 | iOS 15.0 and macOS 12.0 floors, as Flutter's template |
| GoogleTest | v1.18.0 | fetched by CMake |

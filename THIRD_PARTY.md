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
| Nayuki QR-Code-generator | v1.8.0 (2022-04-17) | `720f62bddb7226106071d4728c292cb1df519ceb`; archive SHA-256 `2ec0a4d33d6f521c942eeaf473d42d5fe139abcfa57d2beffe10c5cf7d34ae60` | MIT (stated in its README; no LICENSE file) | C++ differential oracle in `quail/native_test`; produced `quail/test/fixtures/spike_v1_m.txt` |
| GoogleTest | v1.18.0 (2026-08-10) | archive SHA-256 `6e3191c1455468b3fc35a417fb565c1c5071aee1b7e7f85e30cf48a98d37d8b5` | BSD-3-Clause | C++ unit tests |
| OpenCV (opencv-python-headless) | 5.1.0.95 | PyPI wheel | Apache-2.0 | independent decoder check in CI (`quail/tool/independent_decode.py`) |
| zxing-cpp (as decoder) | v3.1.1 | as above | Apache-2.0 | round-trip decoding in the C++ tests |
| cairosvg | 2.9.1 | PyPI | LGPL-3.0-or-later | SVG renderer in `quail/tool/render_check.py` (CI only, never linked or shipped) |
| poppler `pdftoppm` | 26.09.0 locally, distribution package in CI | n/a | GPL-2.0-or-later | PDF renderer in `render_check.py` (CI only, separate process) |
| Google Chrome (headless) | runner default | n/a | proprietary | second SVG renderer in `render_check.py` (CI only) |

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
| GoogleTest | v1.18.0 | fetched by CMake | used from M1 |
| Google Benchmark | v1.10.0 | not used | M1 timing uses `std::chrono` in `encode_bench` |
| miniz | not used | | 3.1.2 is current (2026-07-01); only if ADR 0007 puts PNG in the core |

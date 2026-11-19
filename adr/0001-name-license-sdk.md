# ADR 0001: Name, license and minimum SDK

Status: Accepted (2026-11-19)

## Context

The package family needs a name, a permissive license and an SDK floor that
works with the pinned tooling.

Facts checked on 2026-11-19:

- pub.dev returns 404 for `quail`, `quail_flutter`, `quail_camera`,
  `quail_web`, `quail_cli` and `quail_gallery`, so all six names are free.
- GitHub has no QR project named quail. `quailjs/quail` (archived 2016,
  browser accessibility testing) and `fsdatalab/quail` (SQL inference engine)
  share the word in unrelated domains. Trademark registries were not
  searched by us; the owner accepted the name.
- `very_good_analysis` 11.0.0 requires Dart `^3.13.0`. `camera` 0.12.2 and
  `camera_android_camerax` 0.7.6+1 require Dart `^3.12.0`. `hooks` 2.2.0,
  `code_assets` 2.2.0 and `native_toolchain_c` 0.19.6 require Dart `>=3.10`.
- Current stable on the development machine and on the Flutter release feed:
  Flutter 3.50.0 with Dart 3.14.0, released 2026-11-11.
- zxing-cpp, the one runtime dependency of the reader, is Apache-2.0.

## Decision

- Name: `quail`. Repository: `github.com/Crdzbird/quail-workspace`.
- License: Apache-2.0 for every package. It matches zxing-cpp, includes an
  explicit patent grant and keeps the NOTICE handling in one model.
- Minimum SDK for every package: Dart `^3.13.0`. Flutter packages also
  declare `flutter: ">=3.47.0"`, the first stable release that shipped Dart
  3.13.0 (2026-08-12, from the Flutter release feed).
- Lints: `very_good_analysis` 11.0.0 in every package.
- Platforms in v1: Android, iOS, macOS, Windows, Linux and web for the
  generator and the still-image reader; camera scanning on Android, iOS and
  web, desktop camera subject to ADR 0009.

## Consequences

- Apps on Dart 3.12 or older cannot use quail. That is acceptable for a new
  package family and avoids carrying two lint configurations.
- Every source file carries an SPDX header `SPDX-License-Identifier:
  Apache-2.0`. Vendored code keeps its own headers.

# ADR 0011: Binary size budget per ABI

Status: Accepted (2026-11-19)

## Context

Section 8 asks for an explicit stripped size budget per ABI, for the
generator and the reader separately, tracked in CI so regressions fail the
build. ADR 0010 records today's sizes. M6 and M7 add the reader API, frame
conversion and the in-house second-chance decoder in C++; content parsing
is Dart and does not count.

## Decision

Budgets for `libquail.so` in a release APK (bytes, 16 KB aligned):

| Build | arm64-v8a | armeabi-v7a | x86_64 |
|---|---|---|---|
| Generator only (`reader: false`) | 229,376 (224 KiB) | 212,992 (208 KiB) | 245,760 (240 KiB) |
| Generator and QR reader (default) | 917,504 (896 KiB) | 786,432 (768 KiB) | 983,040 (960 KiB) |

- Headroom over today's sizes: 28 to 33% for the generator and 21 to 23%
  for the default build, for M6 and M7 work. Raising a budget needs an
  ADR update with the reason.
- `tool/check_android_so.sh` takes the budget per ABI and fails when a
  library exceeds it; the CI Android job runs it for both builds.
- iOS, macOS, Windows, Linux and web sizes are recorded in `benchmarks/`
  at M6 and get budgets in this ADR once two measurements exist.

## Consequences

- Size regressions fail CI on Android, the platform most sensitive to it.
- Other platforms are tracked but not yet enforced.

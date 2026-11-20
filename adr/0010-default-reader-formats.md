# ADR 0010: Default reader formats and their size cost

Status: Accepted (2026-11-19)

## Context

The owner chose "the best option" for formats; ADR 0003 vendors zxing-cpp
v3.1.1 with a per-format source manifest, and the build hook already takes
a `formats` user define. Measured on 2026-11-19 (release APK, NDK clang,
`-O3`, stripped by the Flutter Gradle build, `tool/check_android_so.sh`):

| `libquail.so` | arm64-v8a | armeabi-v7a | x86_64 |
|---|---|---|---|
| Reader off (generator only) | 179,248 | 160,300 | 190,400 |
| QR reader (default) | 758,840 | 646,964 | 802,792 |
| All zxing-cpp formats | 1,191,808 | 1,074,564 | 1,304,736 |

Bytes. The QR reader adds 579,592 bytes (566 KiB) on arm64; the other
five format groups (1D, Aztec, Data Matrix, MaxiCode, PDF417) add 432,968
bytes (423 KiB) more.

## Decision

- Default: QR Code only, compiled and enabled. Other format groups are
  opt-in at build time with `hooks: user_defines: quail: formats: [...]`
  (`1d`, `aztec`, `datamatrix`, `maxicode`, `pdf417`).
- The runtime `formats` option selects a subset of what was compiled.
  Asking for a format that was not compiled returns a typed error
  (`formatNotCompiled`) instead of silently reading nothing.
- Micro QR and rMQR, which zxing-cpp reads with the QR group, stay disabled
  at runtime until phase 2 (ADR 0013).
- Generator-only builds (`reader: false`) compile no zxing-cpp source.
- Revised 2026-11-20 (ADR 0011 review): the Chinese and Korean
  multi-byte character sets (ECIs 28 to 32) are opt-in with
  `cjk_charsets: true`; Shift_JIS and every other character set stay in
  the default build.

## Consequences

- Apps that only read QR codes pay about 0.58 MB per ABI, about a fifth
  of the low end of the 3 to 10 MB the research notes for bundled ML Kit
  (E20, not re-measured here).
- Each opt-in group is exercised by a smoke test in CI so it keeps
  building.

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
- Web (ADR 0023, M10): `quail.wasm` with the generator, analyzer and QR
  reader may be at most 522,660 bytes, 278,724 with `gzip -9` (the first
  full build plus 10 percent: 475,146 and 253,386). The CI web job checks
  both.

## Consequences

- Size regressions fail CI on Android, the platform most sensitive to it.
- Other platforms are tracked but not yet enforced.

## Review (2026-11-20)

CI failed this budget from M6 on, while local builds passed. Measured:

- The build hook uses the newest NDK it finds. CI has Flutter's default,
  NDK r28c (clang 19); the local machine had NDK 30 (clang 21 and 22),
  whose code is about 87 KB smaller on arm64. CI is the reference: the
  sizes below are NDK r28c unless marked.
- libquail.so carried about 280 KB of libc++ that a QR reader never
  uses: locale and iostream code, pulled in by zxing-cpp's
  `EscapeNonGraphical` (`std::wostringstream`), and the C++ demangler,
  pulled in by libc++abi's default terminate handler.
- libzueci's Chinese and Korean decoding tables cost about 93 KB.

Owner decision: shrink before raising budgets, and make the Chinese and
Korean character sets opt-in. Changes, none of which touches a decode
hot path:

- `cjk_charsets` build define (default false): quail compiles its
  generated copy of zueci.c (`tool/zueci_quail.py`, checked in CI)
  without ECIs 28 to 32 (Big5, GB 2312, KS X 1001, GBK, GB 18030).
  Shift_JIS stays: QR Kanji mode needs it. Codes in the left-out sets read
  with raw bytes and no text.
- zxing-cpp's `Utf.cpp` is compiled with its `EscapeNonGraphical` renamed
  and quail supplies the same function without streams
  (`third_party/zxing-cpp/quail/escape_non_graphical.cpp`); a native test
  checks identical output for every code point.
- On Android, `__cxa_demangle` points to a stub (`--defsym`), so an abort
  message shows the mangled type name.
- Considered and rejected: `-Os` with ThinLTO (12% smaller, decoding 1.8
  to 2.6 times slower) and `-O3` with ThinLTO (16 KB on arm64, none on
  x86_64, desktop timings 5 to 17% slower).

| arm64-v8a (r28c, hook flags) | Bytes |
|---|---|
| Before | 978,976 |
| Without Chinese and Korean tables | 885,424 |
| Also without streams and demangler | 537,976 |

A local release APK (NDK 30) went from 862,424, 751,960 and 928,112 bytes
to 563,328, 535,428 and 620,984 (arm64, armeabi-v7a, x86_64); decode
times and the photo corpus results are unchanged. Budgets stay as they
are; the r28c measurements above put the default build roughly 40% under
them, and the CI run of this change records the reference sizes.


## Update (2026-12-19)

zxing-cpp 3.2 formats escapes without streams itself, so the renamed
`Utf.cpp` and quail's replacement are gone. `tool/verify.sh android` now
runs the budget checks that CI ran.

zxing-cpp 3.2.2 takes `quail.wasm` from 507,270 to 533,079 bytes (both with
Emscripten 7.0.5), over the web budget. Building with `-flto` brings it to
500,452 bytes, 269,848 with `gzip -9`, so the budget stays.

The generator-only library had grown past its budget (arm64-v8a 251,232
bytes in the last CI run). A build with `reader: false` is now compiled
with `-Os`, and the Android linker folds identical functions
(`--icf=safe`). With NDK r28c this takes the library from 244,096 to
214,160 bytes on arm64-v8a, 239,516 to 190,524 on armeabi-v7a and 263,272
to 216,328 on x86_64. Release APK sizes with the newest NDK installed here:
216,032, 195,200 and 217,376 bytes. No budget is raised. The default build keeps `-O3`: the reader decodes twice as slowly with `-Os`.

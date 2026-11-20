# Web backend benchmarks (M10)

Recorded 2026-11-20 on an Apple M3 Max, Chrome (stable, headless through
`dart test -p chrome`), Emscripten 6.0.13. ADR 0023.

## Module size

| File | Bytes | `gzip -9` |
|---|---|---|
| `quail.wasm` (generator, analyzer, QR reader, `-Os`) | 475,146 | 253,386 |
| `quail.js` (Emscripten loader) | 6,450 | |
| `quail_reader_worker.js` | 2,114 | |

The M0 spike module (reader only) was 312,749 bytes. The ADR 0011 budget
is 522,660 bytes and 278,724 gzipped.

## Core calls in the browser

p50 of 30 runs, random A-Z payloads at level M, liquid modules for
geometry and SVG, a version 3 code at 6 px per module for reading.

| Case | dart2js | dart2wasm |
|---|---|---|
| 150 characters (version 6): encode | 299 us | 300 us |
| 150 characters: geometry | 201 us | 301 us |
| 150 characters: SVG | 300 us | 299 us |
| 3000 characters (version 38): encode | 5,300 us | 5,400 us |
| 3000 characters: geometry | 2,299 us | 2,500 us |
| 3000 characters: SVG | 3,500 us | 3,500 us |
| `decodeFrame` on the page | 1,100 us | 1,199 us |
| `QuailReader` round trip through the Web Worker | 1,399 us | 2,599 us |

Browser timers are coarse (about 100 us here), so the small cases are
approximate.

## Native cost of the shared marshalling

`tool/bench_api.dart` and `tool/bench_reader.dart` (JIT) on `main` before
M10 and on this branch, same machine, same session. p50 in microseconds.

| Case | Before | After |
|---|---|---|
| version 6 encode | 127 | 139 |
| version 6 geometry | 107 | 101 |
| version 6 SVG | 167 | 145 |
| version 38 encode | 3,967 | 3,894 |
| version 38 geometry | 1,478 | 1,465 |
| version 38 SVG | 2,574 | 2,552 |
| read one code, balanced | 1,055 | 1,002 |
| read no code, balanced | 1,345 | 1,454 |

The differences are within run-to-run noise. The native library is
unchanged by M10.

## Tests

- `quail`: 307 tests on the VM; 301 in Chrome with dart2js and 301 with
  dart2wasm, including every encoder and geometry golden byte for byte and
  1,500 random payloads where the pure-Dart and WASM encoders agree.
- The gallery's dart2js and dart2wasm builds were opened in a browser:
  every showcase page renders, Verify reads back, no console errors.
  Camera scanning on the web was not checked (the browser blocks the
  camera).

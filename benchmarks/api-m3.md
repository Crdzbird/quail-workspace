# Dart API benchmarks (M3)

Recorded 2026-11-19 on an Apple M3 Max with `quail/tool/bench_api.dart`
(JIT with `dart run`, AOT with `dart build cli`). Random A-Z payloads at the
default level M; geometry uses liquid modules.

| Case | AOT sync p50 / p95 | AOT isolate p50 / p95 | JIT sync p50 / p95 |
|---|---|---|---|
| 150 characters (version 6): encode | 153 / 264 us | 220 / 512 us | 165 / 395 us |
| 150 characters: geometry | 97 / 193 us | 120 / 126 us | 136 / 348 us |
| 150 characters: SVG | 168 / 259 us | | 215 / 347 us |
| 3000 characters (version 38): encode | 5041 / 5982 us | 5431 / 6673 us | 5340 / 6322 us |
| 3000 characters: geometry | 1855 / 2879 us | 2107 / 4050 us | 2221 / 3715 us |
| 3000 characters: SVG | 3465 / 4249 us | | 3902 / 5575 us |

Isolate overhead is about 70 to 250 us. Guidance in the API docs: call
`encode` and `geometry` synchronously up to about version 20 (well under
1 ms on desktop) and use `encodeInBackground` and `geometryInBackground` above that
or on slower devices. Phone numbers are not measured yet (M11).

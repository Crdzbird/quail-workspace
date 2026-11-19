# ADR 0008: Reader threading and frame transport

Status: Accepted (2026-11-19), transport revised 2026-11-19 before
implementation (see Transport)

## Context

R13 and R22 ask for decoding off the UI isolate, zero-copy or single-copy
frame transport, the Y plane used directly as grayscale, latest-frame-wins
back-pressure, cancellation, options that change at runtime, and no memory
growth over long runs. Camera plugins deliver frames to Dart as `Uint8List`
planes (one copy already made by the plugin). The web has no isolates and
is handled by a Worker in M10.

The M5 package review found a pure-Dart reader that throws uncaught
`RangeError`s and null-check errors on malformed input and has no image
size cap. Those failures must be impossible by construction here.

## Decision

- `QuailReader` owns one long-lived worker isolate. The worker holds the
  native decoder session; the UI isolate never calls the decoder.
- Transport: the UI side copies each frame's needed plane (the Y plane for
  YUV, the single plane for gray8, RGBA8888 and BGRA8888) once into native
  memory and sends its address to the worker, which calls the decoder with
  a normal (non-leaf) FFI call and frees the memory afterwards. A leaf call
  reading the Dart buffer in place would avoid the copy but would block
  garbage collection for the whole isolate group, the UI isolate included,
  for the length of a decode. Strides, rotation and crop travel as
  integers; conversion happens in C++, never per pixel in Dart.
- Back-pressure: the UI side keeps one pending slot. While the worker is
  busy, a newer frame replaces the pending one and the dropped count is
  reported in each result. `scan()` streams cancel by closing the
  subscription; pending frames are dropped and late results discarded by
  request id.
- Options are immutable values sent to the worker and applied from the
  next frame. Adaptive escalation runs passes in order and checks the
  per-frame time budget between passes; a pass already running is not
  interrupted.
- Every native entry point validates its frame before reading it:
  non-null buffer, width and height from 1 to 8192, total pixels at most
  33,554,432 (8192 x 4096), stride at least the row size, buffer length at
  least `stride * (height - 1) + row size`, at most 16 codes per frame.
  Violations return a typed status; no exception crosses the C ABI
  (ADR 0003) and none reaches Dart as anything but a `QuailException`.
- Native allocations are scoped to one call and freed before it returns;
  results are copied into Dart memory (as in M3, never finalizer-backed
  external data across isolates).

## Consequences

- One copy per frame (plugin bytes to native memory), no per-pixel Dart
  code, and the UI isolate never blocks on decoding or on the worker's GC
  safepoints.
- Dropped and unprocessed frames are freed by the side that owns them at
  that moment; closing the reader frees anything still pending.
- A native decode pass cannot be cancelled midway; worst-case latency is one
  pass (measured per preset in M7).
- Fuzzing covers the frame validation (wrong stride, size mismatch, zero
  size, huge dimensions) in the existing libFuzzer harness; ASan and LSan
  run on it in CI, and the 8-hour soak test lands in M11.

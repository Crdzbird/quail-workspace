# ADR 0076: Data streams

Status: Accepted (2026-12-26)

## Context

Feature 43 of the roadmap to 1.0, second wave: a file sent from one
screen to a camera as a looping series of codes, offline. A camera
misses frames (blur, a hand in the way, frames shown between two
captures) and starts at any point of the loop, so the receiver cannot
count on any particular frame. Split codes (ADR 0056) stop at 16 codes
and need every one of them.

## Decision

- `QrDataStream` cuts the file into blocks of `blockSize` bytes (96 by
  default) and makes an LT fountain code (M. Luby, 2002): frame n XORs a
  set of blocks chosen by its seed, n + 1. The seed draws a degree from
  the robust soliton distribution (`c` 0.1, `delta` 0.05), then that many
  distinct blocks uniformly. Any set of frames a little larger than the
  block count rebuilds the file, so a lost frame costs only the time of
  one more frame.
- The random numbers are a 32-bit xorshift seeded through MurmurHash3's
  finalizer, with multiplications split into 16-bit halves, and the
  distribution's logarithm is a series in plain arithmetic: the VM,
  JavaScript and WebAssembly pick the same blocks, which a test pins.
- A frame is binary, one byte segment: a 17-byte header, the marker
  0xF5 (never the first byte of UTF-8 text), stream id (2 bytes), file
  length (4), block size (2), seed (4) and the CRC-32 of the whole file
  (4), then one block's worth of XORed data. Every frame of a stream has
  the same length, so every code has the same version.
- `QrStreamReceiver` takes scanner results (`add`) or raw bytes
  (`addBytes`), in any order and with repeats, keeping one decoder per
  stream id, length, block size and CRC. The decoder runs Gaussian
  elimination over GF(2) as frames arrive: each frame is reduced against
  the rows kept so far and kept only when it adds information; once the
  rows reach the block count, back substitution solves every block and
  the file is returned when its CRC-32 matches. Peeling, the classic LT
  decoder, was tried first: it needs a mean of 1.39 to 1.76 frames per
  block, against 1.02 to 1.22 by elimination (table below).
  `progress` reports useful frames, blocks, frames read and duplicates.
- `QuailDataStream` in quail_flutter shows frame after frame at
  `framesPerSecond` (8 by default), each a `QuailSymbol` at level L by
  default: a frame that fails to read is simply replaced by a later one.

## Verification

- Frames needed per block, 1,000 streams each, frames taken in order
  (`dart run tool/stream_overhead.dart`), with peeling's mean on the same
  frames:

  | Blocks | Mean | Median | 95th percentile | Worst | Peeling mean |
  |---|---|---|---|---|---|
  | 8 | 1.222 | 1.125 | 1.625 | 3.250 | 1.762 |
  | 16 | 1.150 | 1.125 | 1.375 | 2.688 | 1.696 |
  | 32 | 1.096 | 1.063 | 1.281 | 1.781 | 1.627 |
  | 64 | 1.047 | 1.031 | 1.141 | 1.531 | 1.556 |
  | 128 | 1.030 | 1.016 | 1.094 | 1.625 | 1.472 |
  | 256 | 1.015 | 1.008 | 1.031 | 1.422 | 1.393 |

  The test runs 100 streams of 64 blocks and expects a mean below 1.1.
- A 3,000-byte file of 47 blocks rebuilds from frames with 30% dropped,
  shuffled, and the first ten sent twice; the test checks that the
  duplicates are counted and that fewer than 1.5 frames per block were
  used.
- Frames rendered by the core at 3 pixels per module read back to their
  exact bytes and rebuild a 500-byte file; in quail_flutter the widget's
  frames, captured from the screen every 100 ms, read back in order and
  rebuild a 300-byte file.
- Frame sizes at the block sizes tried, from the same script: 32 bytes
  gives a 49-byte frame, version 3 at L; 64 gives 81 bytes, version 5; 96
  gives 113 bytes, version 6; 128 gives 145 bytes, version 7; 256 gives
  273 bytes, version 11.
- The CRC-32 gives 0xCBF43926 for the digits 1 to 9, and the first random
  numbers and block choices are pinned; the tests pass on the VM and in
  Chrome compiled to JavaScript and to WebAssembly.

## Consequences

- Small files pay more: at 8 and 16 blocks a mean of 22% and 15% extra
  frames, and an unlucky stream needed up to 3.25 times the block count
  when one block was rarely drawn. Larger blocks mean larger codes: the
  default 96 bytes gives version 6. How fast a real phone catches frames
  from a real screen was not measured.
- Elimination work grows with the square of the block count, so large
  files want bigger blocks rather than more of them.
- The receiver keeps every stream it sees until it is dropped; it has no
  timeout. A stream id is 16 bits, and the CRC tells two files with the
  same id apart.
- Frames are not encrypted or signed; signed codes (ADR 0054) or sealed
  payloads would have to wrap the file.

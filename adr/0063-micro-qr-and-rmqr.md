# ADR 0063: Micro QR and rMQR

Status: Accepted (2026-12-26)

## Context

Feature 30 of the roadmap to 1.0: tiny labels, components, tubes and
jewellery tags need codes smaller than QR version 1. Micro QR (ISO/IEC
18004, M1 to M4, 11 to 17 modules) and rectangular Micro QR (rMQR,
ISO/IEC 23941, 7 to 17 by 27 to 139 modules) exist for that. ADR 0013
deferred both.

## Decision

- Reading: zxing-cpp 3.2.2, vendored, reads both formats under the same
  build flag as QR. The core's format groups now map Micro QR (bit 2) and
  rMQR (bit 4) to them instead of returning `QR_ERR_UNSUPPORTED`, so
  `compiledFormats()` includes them in every build that reads.
- Writing Micro QR: `encodeMicro(text, ecc:)` in Dart picks the smallest of
  the eight version and level choices (ISO/IEC 18004 Table 9) in numeric,
  alphanumeric or ISO/IEC 8859-1 byte mode, with Micro QR's mode and count
  lengths and terminators. Function patterns, codeword placement, the four
  masks and the 15 bit format information (BCH with generator 0x537,
  XOR 0x4445) mirror zxing-cpp's decoder, read from the vendored source.
  The mask is chosen by the standard's edge score.
- M1 and M3 end their data with a 4 bit codeword. zxing-cpp's decoder and
  the standard's description could place those 4 bits differently, so
  `encodeMicro` keeps data in whole codewords and the 4 bit codeword is
  always 0000, which reads the same either way, at the cost of 4 bits of
  M1 and M3 capacity.
- `QrMicroCode` holds a symbol and rasterizes it; `QuailMicroCode` in
  quail_flutter draws one.
- Writing rMQR is not offered: its corner, sub-finder and alignment
  pattern drawing could not be checked against ISO/IEC 23941 here, and a
  symbol one reader accepts may still be wrong for others.

## Verification

Twelve chosen payloads, covering M1 to M4 at levels L, M and Q and every
mode, and a sweep of more than 150 payloads over three alphabets, lengths
1 to 35 and every level, all read back with zxing-cpp; Latin-1 bytes
arrive unchanged; payloads too long or outside ISO/IEC 8859-1 are
refused.

## Consequences

- Micro QR has no ECI, so byte payloads are ISO/IEC 8859-1; readers may
  not label them as text without a hint.
- Few phone cameras read Micro QR or rMQR; they suit closed systems with
  their own scanners, such as quail's.

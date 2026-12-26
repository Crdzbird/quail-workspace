# ADR 0082: Paper backup

Status: Accepted (2026-12-26)

## Context

Feature 49 of the roadmap to 1.0, final round: a file kept on paper,
such as recovery keys, a password vault export, a contract or a small
archive, printed across pages of dense codes so that it can be restored
from scans years later. Paper gets lost, torn and stained, so losing a
whole page must not lose the file. Split codes (ADR 0056) stop at 16
codes and need every one; data streams (ADR 0076) are made for a screen
that keeps showing frames, not for a fixed set of printed pages.

## Decision

- `QrPaperBackup.of(data)` cuts the file into chunks of `chunkSize`
  bytes (300 by default; the last chunk is padded with zeros), puts
  `perPage` codes on a page (12 by default) and, after every `groupPages`
  data pages (4 by default), `parityPages` parity pages (1 by default).
  `QrBackupLayout` holds these numbers and maps pages, slots and chunks;
  only the last group may have fewer data pages.
- Parity runs across pages, slot by slot: slot s of parity page r of a
  group holds, byte by byte in GF(2^8) (QR's field, polynomial 0x11D),
  the sum of slot s of each data page c of the group times the Cauchy
  matrix entry 1 / (r + m + c), where m is the number of parity pages.
  Every square part of a Cauchy matrix is invertible, so this is a
  Reed-Solomon style erasure code: any m pages of a group, data or
  parity, may be lost, and with m = 1 a group of 4 data pages costs one
  page in five. Chunks past the end of the file count as zeros, which the
  restorer knows.
- `QrBackupCode` is the binary payload of one code: a 28-byte header,
  then one chunk. The header is the marker 0xBA (never the first byte of
  UTF-8 text), the format version 1, then big-endian the backup id (4
  bytes, the file's CRC-32 by default), page (2), slot (1), page count
  (2), codes per page, data and parity pages per group (1 each), chunk
  size (2), file length (4), the file's CRC-32 (4) and the CRC-32 of
  everything before it and of the chunk (4). A code whose CRC fails, or
  whose header does not fit its layout, is refused.
- `QrBackupRestorer` takes every code read, from `QrReadResult`s or raw
  bytes, in any order and with repeats, and keeps one assembly per backup
  id, file CRC and layout. After each code it counts, per group and slot,
  the codes it has against the data chunks it needs; once every slot has
  enough, it solves the lost chunks by Gaussian elimination over GF(2^8)
  and returns the file when its CRC-32 matches. `rejected`, `duplicates`,
  `codes` and `unread` report progress. All of this is pure Dart and runs
  on the web.
- `qrCode(page, slot)` encodes a code in binary at level M by default,
  without raising the level, so every code of a backup has the same
  version: chunks of 100, 200, 300, 400 and 600 bytes give versions 8,
  11, 13, 16 and 20.
- quail_cli adds `quail backup <file>`, which writes a print-ready A4
  PDF (`backupPdf`): a header with the file name, backup id, page number,
  page kind, length, CRC-32 and a restore hint, then the codes in a grid
  (3 by 4 by default) laid out with the label sheet template (ADR 0058),
  each with a 4 module quiet zone and a caption, drawn as merged module
  runs on the shared PDF writer, with Flate-compressed page contents.
  `--codes` also writes the codes as base64 lines. `quail restore`
  reads PNG scans (8-bit gray or RGB, with or without alpha; a small
  decoder on `dart:io`'s zlib, `pngFrame`) with the still image reader
  pipeline, up to 16 codes a page, or text files of base64 codes, and
  writes the file, or lists the pages with codes still unread.

## Verification

- A 31,330-byte file (seven ADRs joined) with the defaults gives 12 A4
  pages, 3 of them parity, 138 codes of version 13 in a 720,980-byte PDF;
  each code is 55.75 mm wide, 0.724 mm per module. Poppler's `pdftoppm`
  rendered it to PNG at 300 dpi (RGB) and at 200, 150 and 100 dpi
  (gray); with one page's PNG deleted each time, `quail restore` read all
  126 remaining codes, rejected none and wrote a file identical to the
  original (`cmp`). At 300 dpi the restore took 3.1 s of wall time
  including `dart run` start-up.
- Tests in quail: a 1,500-byte file in 120-byte chunks, 4 codes a page
  and groups of 2 data pages gives 13 chunks on 6 pages (pages 3 and 6
  parity); each page is rendered by the core as one image of its codes
  and read with the still image pipeline, 21 codes in all, and the file
  is restored. Losing any one of the 6 pages, with the rest shuffled and
  the first codes repeated, restores the file; losing two data pages of
  one group does not, and the restorer returns null rather than a wrong
  file. With 2 parity pages a 5,000-byte backup of 15 pages restores with
  two pages lost in each of two groups. A code with one byte flipped is
  rejected by its CRC and counted. The tests pass on the VM and in Chrome
  compiled to JavaScript and to WebAssembly.
- Tests in quail_cli run both commands end to end: the PDF has a page
  per backup page and compressed contents, the base64 codes restore with
  a page left out and fail with a whole group's worth missing, and a
  code written as a PNG with the Sub filter decodes pixel for pixel and
  restores.

## Consequences

- The scans were Poppler renderings, not paper through a printer and a
  scanner or a phone; blur, skew and stains from real scans were not
  measured. The 100 dpi result (2.85 pixels per module) shows headroom,
  not what a real scanner at that resolution gives.
- A group survives the loss of up to `parityPages` whole pages; losing
  scattered codes is fine as long as no slot of a group loses more than
  that many. Beyond that the file cannot be restored, and nothing of a
  partial file is returned.
- The 4-byte id and the CRC-32 tell backups apart; codes are neither
  encrypted nor signed, so a secret should be encrypted before it is
  printed.
- `quail restore` reads only 8-bit, non-interlaced PNG and base64 text;
  other formats (JPEG, PDF, TIFF) must be converted first. The CLI keeps
  ADR 0058's limits: it is unpublished and run with `dart run`, and its
  PDF header prints characters outside Latin-1 as `?`.
- The file name is printed on the pages but not stored in the codes, so
  `quail restore` writes to the name given with `--out`.

# ADR 0056: Split codes

Status: Accepted (2026-12-26)

## Context

Feature 23 of the roadmap to 1.0: some payloads, long texts, contact
cards with notes, configuration, are too large for a code people can scan
comfortably. QR's structured append mode links up to 16 symbols that a
reader joins. quail could read the headers (ADR 0013) but not write them.

## Decision

- `SegmentMode.structuredAppend` (mode indicator 0011) in the reference
  encoder writes the 20 bit header: 4 bits of position, 4 bits of count
  less one, and the 8 bit parity, the XOR of every byte of the whole
  message (ISO/IEC 18004:2015 8.3). The native encoder is unchanged; split
  codes are built by the Dart reference encoder.
- `splitCodes(text, ecc:, maxVersion:)` encodes the text as UTF-8 and finds
  the fewest parts that fit `maxVersion`, up to 16, cut into parts of even
  size between characters, so each part also reads as text on its own.
  Non-ASCII text carries ECI 26 (UTF-8) in every part. All parts use the
  smallest version that holds the largest, so they look alike. More than
  16 parts is an `ArgumentError`.
- `QrSplitAssembler` takes every scanned result, in any order and with
  repeats, groups them by the sequence id the reader reports, and returns
  the joined text when the last part arrives; `progress` says how many
  parts of each sequence are in.
- `QuailSymbol` in quail_flutter draws an already encoded `QrCode`, such
  as a part.

## Verification

A 60 line text with accents and Japanese splits into parts that zxing-cpp
reads with the right positions and count, and joins back identical from
the parts in reverse order with a repeat; 900 ASCII characters at level H
split without ECI and join back; a payload needing more than 16 parts is
refused.

## Consequences

- Readers without structured append support show each part on its own;
  since parts are cut between characters, each is still readable text.
- The scanner widget does not join parts by itself; apps feed its results
  to an assembler, as with batch scanning.

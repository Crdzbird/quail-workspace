# Review of five pub.dev QR packages (2026-11-19)

Read from pub.dev and the linked GitHub sources only; nothing was installed
or run. The published archives were not compared with the repositories.
Findings feed ADR 0012 and the backlog below.

## Summary

| Package | What it is | Overlap with quail | Verdict |
|---|---|---|---|
| qr_code_vision 0.1.2 | Pure-Dart port of jsQR: locate and decode one code, with frame-to-frame tracking | Reader (M6 to M8) | Unmaintained since 2024; crashes on malformed input |
| artistic_qr 1.0.1 | Pure-Dart encoder and styled renderer | Generator (M1 to M5), payload builders (R20) | Closest competitor; validation missing in release builds |
| flutter_release_x 0.7.0 | Release CLI that prints a QR of the download link | None | Not a QR library; unsafe for quail releases |
| qr_flutter_new 1.0.2 | Copy of qr_flutter 4.1.0 with a logo circle and a gradient | Generator | Abandoned; published code does not match its repository |
| qr_plus 1.4.0 | qr_flutter and mobile_scanner wrapper with split, expiring and "encrypted" codes | Generator and reader wrappers | Broken cryptography |

## Features quail does not have yet

| Feature | Seen in | Where it would fit |
|---|---|---|
| Payload builders (Wi-Fi, vCard, calendar, mailto, SMS, geo) | artistic_qr | Planned in R20 and ADR 0012 |
| Frame with a call-to-action caption | artistic_qr | R4 frame and caption helper (open since M4) |
| Named scannability warnings (low contrast, quiet zone, small modules, logo too large) | artistic_qr | R6 analyzer (M9), which also decodes the render |
| Style presets saved and loaded as JSON | artistic_qr | Candidate for M12 |
| Star, leaf and bar module shapes | artistic_qr | Candidate custom shapes (R3 custom path builders) |
| Halftone and colour-blend photo embedding | artistic_qr | Candidate; must stay inside the safe envelope |
| 3D extrude, shadow and emboss | artistic_qr | Candidate effect layer |
| Frame-to-frame tracking with a 4x4 transform for overlays | qr_code_vision | R17 homography and smoothing (M7) |
| Carrying the last good content across failed frames | qr_code_vision | R16, with a `fresh` flag (ADR 0012) |
| Split, expiring or signed codes | qr_plus | Not in v1; only with real cryptography (ADR 0012) |

## Security findings

- qr_plus: `Encrypter(AES(Key.fromUtf8(encryptionKey)))` with
  `IV.allZerosOfLength(16)` (verified in
  `lib/src/model/src/qr_plus_data_crumb.dart`, lines 196 to 220). The
  review reports that the `encrypt` 5.x default mode is CTR, so every code
  reuses one keystream with no authentication. It also reports a key
  shipped through a `.env` file, expiry checks that accept future
  timestamps, and NTP errors that fall back silently to the device clock.
- qr_code_vision: no try/catch or size cap around `decode` and `locate`;
  malformed bitstreams raise `RangeError` and null-check errors; byte mode
  ignores ECI and invalid UTF-8 becomes empty text; cached content can be
  attached to a new location without a plausibility check.
- artistic_qr: SMS message appended without encoding; Wi-Fi and geo checks
  are `assert`s, absent in release; network images loaded with no scheme,
  size or time limits; `validate()` never decodes the output.
- flutter_release_x: runs config commands through a shell, prints tokens
  and secrets, stores OAuth tokens in plain JSON, shares uploads with
  anyone.
- qr_flutter_new: published version cannot be traced to a commit.

## Lessons applied to quail

1. Native and Dart readers return typed errors, never exceptions, and
   validate sizes before allocating (ADR 0008).
2. Text decoding follows ECI and reports invalid UTF-8 with the raw bytes
   (ADR 0012).
3. Parsers and builders validate and escape in release builds, with limits
   (ADR 0012).
4. ContentGuard is advisory and offline; quail never acts on content by
   itself; stale results are marked (ADR 0012).
5. No home-made cryptography; any future signed codes use AEAD or Ed25519
   (ADR 0012).
6. Releases are built from tagged commits with an SBOM (M11), and quail's
   own release tooling never prints secrets.
7. Every vendored and original file keeps its SPDX header.

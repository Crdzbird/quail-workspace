# ADR 0068: Compressed payloads

Status: Accepted (2026-12-26)

## Context

Feature 35 of the roadmap to 1.0, second wave: a QR code grows with its
payload, and contacts, JSON tickets and long texts quickly need versions
of 40 modules a side or more. General compressors such as DEFLATE gain
little on a few hundred bytes, because they have nothing to start from.
Short payloads of one kind repeat the same pieces (`BEGIN:VCARD`,
`"status":"active"`, `https://www.`), so a dictionary built in helps.
Other scanners cannot expand anything, so a compressed code must still
give them something to open.

## Decision

- `compressPayload(text, link:)` in quail, pure Dart and web safe, packs
  the UTF-8 text with each built-in `QrDictionary` (`url`, `json`,
  `contact`, `wifi`, `text`) and keeps the smallest. The result is the
  app owner's fallback `link`, then `QZ1.`, then the data, so other
  scanners open the link with the data in it, and the page there can
  expand it. `expandPayload` returns the text, or null.
- The packed bytes are a varint of the length times 8 plus the
  dictionary index, then an LZ77 parse against the dictionary and the
  text before each point: a match flag, a 5 bit match length (3 to 34)
  and the match position at even odds, or an 8 bit literal in one of
  five trees chosen by the class of the previous byte. Everything is
  range coded as in LZMA, with 11 bit probabilities that adapt by a
  sixteenth; the literal trees start from the byte counts of the
  dictionary. A match is put off by a byte when the next one is longer.
  The coder ends on the value with the most trailing zero bits and drops
  trailing zero bytes, which the decoder reads back as zeros. Only
  integer arithmetic below 2^53 is used, so the VM, dart2js and
  dart2wasm give the same bytes.
- The bytes are written in base 41, two bytes in three characters, with
  the QR alphanumeric characters that are safe in a URL path or
  fragment: digits, capitals and `$*+-:`. Space, `%`, `.` and `/` are
  left out, so nothing is escaped and no dot segment is removed. A link
  in capitals such as `HTTPS://Q.EXAMPLE/` keeps the whole payload in
  alphanumeric mode, 5.5 bits a character.
- `CompressedParser` is registered first in `ContentRegistry.standard()`
  (priority 200): a compressed payload is expanded and parsed again, so a
  compressed contact reads as a `ContactContent`, a link as a
  `UrlContent`. Payloads that do not expand are left to the other
  parsers, which see the fallback link.
- `compressCode(text, link:, options:)` encodes both forms and returns a
  `QrCompression` with the dictionary, both codes and `smaller`.

## Verification

The tests round trip a corpus of 11 payloads written for them (3 links,
2 JSON documents, 2 vCards, 2 Wi-Fi codes and 2 sentences), accented
text, emoji, every ASCII byte and a 300 line text; render every compressed
code, read it back with quail's reader and expand it; check that a
contact, a Wi-Fi code, a link and text parse as those contents; and pin
one payload character for character, which passes on the VM and in
Chrome with dart2js and dart2wasm.

Measured on the corpus at level M, with the link `HTTPS://Q.EXAMPLE/`:

| Payload | Bytes | Packed | Payload characters | Version |
|---|---|---|---|---|
| Event link with UTM query | 82 | 29 | 66 | 5 to 4 |
| Shop link | 67 | 33 | 72 | 5 to 4 |
| Play Store link | 67 | 14 | 43 | 5 to 3 |
| JSON ticket | 148 | 64 | 118 | 8 to 5 |
| JSON order | 127 | 49 | 96 | 8 to 5 |
| vCard, 10 lines | 194 | 70 | 127 | 10 to 6 |
| vCard, 9 lines with address | 223 | 104 | 178 | 11 to 7 |
| Wi-Fi WPA | 60 | 30 | 67 | 4 to 4 |
| Wi-Fi SAE | 60 | 30 | 67 | 4 to 4 |
| Sentence, 142 bytes | 142 | 81 | 144 | 8 to 6 |
| Sentence, 128 bytes | 128 | 73 | 132 | 8 to 6 |

In all, 1298 bytes pack into 577 (44 percent), 9 of the 11 codes get
smaller, and the versions add up to 54 instead of 76: the first vCard
goes from 57 to 41 modules a side, about half the area. Without a link
the versions add up to 46 and all 11 get smaller; with a link in small
letters and a fragment, `https://q.example/#`, they add up to 57.

## Consequences

- Only quail expands the data. The page at the fallback link needs its
  own decoder; quail ships none for JavaScript, but a Dart server or a
  Dart web page can call `expandPayload`.
- The link costs room: the two Wi-Fi codes save half their bytes but
  stay at version 4 behind an 18 character link. `compressCode` reports
  `smaller` so the app can keep the plain code.
- The Play Store link starts with a piece of the `url` dictionary, so
  its saving is the best case; payloads unlike every dictionary still
  gain from the primed literal trees, but less.
- There is no checksum: QR's error correction protects the data, and a
  payload that does not decode, or decodes into invalid UTF-8, is not
  expanded.
- The dictionaries and the coder are part of the format: changing them
  needs a new tag (`QZ2.`). Packing tries every dictionary and searches
  matches by brute force, fine for QR sized payloads.

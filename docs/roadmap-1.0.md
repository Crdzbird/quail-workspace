# Roadmap to 1.0

quail 1.0.0 is ready in the code but not published: the owner chose 31
features first (2026-12-26), so that quail is more than one more QR
library. All 31 were built on one branch, one commit each, with a design
record, tests and a section on the gallery's Features tab, checked
together and merged in pull request 23. Before them came logos the code
wraps (ADR 0031), the 1.0 API (ADR 0032), and fixing risky styles and
sizing prints (ADR 0033). The owner then chose 15 more, listed under
Second wave.

| # | Feature | What it is | Record |
|---|---|---|---|
| 1 | Words carved into the code | A short label set in a font and cut into the modules like a logo | [ADR 0034](../adr/0034-words-carved-into-codes.md) |
| 2 | Display mode | Showing a code on a screen at full brightness, with a share sheet | [ADR 0035](../adr/0035-display-mode.md) |
| 3 | Localized scanner UI | Scanner messages, hints and permission screens in several languages | [ADR 0036](../adr/0036-localized-scanner.md) |
| 4 | Colour-blind checks | Contrast checks that also simulate the three common kinds of colour blindness | [ADR 0037](../adr/0037-colour-blind-checks.md) |
| 5 | Auto zoom and torch | The scanner applying its own zoom and light hints | [ADR 0038](../adr/0038-auto-zoom-and-torch.md) |
| 6 | Smaller codes | A payload optimizer that finds the shortest encoding and reports the saving | [ADR 0039](../adr/0039-smaller-codes.md) |
| 7 | Codes that fit the app | Theme colours and dark mode, and drawn icons picked from the payload | [ADR 0040](../adr/0040-codes-that-fit-the-app.md) |
| 8 | Accessible scanner | Spoken and haptic guidance from the reader's hints | [ADR 0041](../adr/0041-accessible-scanner.md) |
| 9 | Preset library | 50 or more curated, tested looks as named presets | [ADR 0042](../adr/0042-preset-library.md) |
| 10 | More symbologies | Reading Data Matrix, Aztec and PDF417, opt-in | [ADR 0043](../adr/0043-more-symbologies.md) |
| 11 | Batch scanning | Collecting many codes, removing duplicates, exporting a list | [ADR 0044](../adr/0044-batch-scanning.md) |
| 12 | Scan from anywhere | Drag and drop, clipboard and the share sheet as code sources | [ADR 0045](../adr/0045-scan-from-anywhere.md) |
| 13 | Content actions | Open a link with a safety preview, join Wi-Fi, add a contact or event | [ADR 0046](../adr/0046-content-actions.md) |
| 14 | Damage map | Which modules matter most, and a scratch simulator | [ADR 0047](../adr/0047-damage-map.md) |
| 15 | Scan simulator | What still reads under blur, tilt, glare, dim light and distance | [ADR 0048](../adr/0048-scan-simulator.md) |
| 16 | Payment and device codes | EMVCo merchant QR, UPI, Swiss QR-bill and Matter pairing codes | [ADR 0049](../adr/0049-payment-and-device-codes.md) |
| 17 | Custom shapes | Your own glyph as module or eye shape, checked against the envelope | [ADR 0050](../adr/0050-custom-shapes.md) |
| 18 | Full exports | SVG and PDF exports with the logo and every brush the widget draws | [ADR 0051](../adr/0051-full-exports.md) |
| 19 | Brand kit | A complete look made from a logo | [ADR 0052](../adr/0052-brand-kit.md) |
| 20 | Smart placement | The calmest spot on a poster or photo for a code, and its size there | [ADR 0053](../adr/0053-smart-placement.md) |
| 21 | Signed codes | Payloads signed by the generator and checked by the scanner | [ADR 0054](../adr/0054-signed-codes.md) |
| 22 | Rotating ticket codes | Payloads that change every few seconds, morphing between values | [ADR 0055](../adr/0055-rotating-ticket-codes.md) |
| 23 | Split codes | Large payloads over up to 16 linked codes (structured append) | [ADR 0056](../adr/0056-split-codes.md) |
| 24 | Maker exports | Merged outlines as SVG or DXF, and STL for 3D printing | [ADR 0057](../adr/0057-maker-exports.md) |
| 25 | CLI and label sheets | `quail_cli` turning a CSV into print-ready label sheets | [ADR 0058](../adr/0058-label-sheets.md) |
| 26 | Motion exports | Reveal and morph animations as GIF, every frame read back | [ADR 0059](../adr/0059-motion-exports.md) |
| 27 | Code designer widget | A ready-made widget where users design a code with a live verdict | [ADR 0060](../adr/0060-code-designer.md) |
| 28 | Web component | An npm `<quail-code>` element on the WebAssembly core | [ADR 0061](../adr/0061-web-component.md) |
| 29 | Print grading | Grading a photo of a printed code under ISO/IEC 15415 | [ADR 0062](../adr/0062-print-grading.md) |
| 30 | Micro QR and rMQR | Reading both small variants, writing Micro QR | [ADR 0063](../adr/0063-micro-qr-and-rmqr.md) |
| 31 | Picture codes | A photo or illustration drawn into the modules (halftone) | [ADR 0064](../adr/0064-picture-codes.md) |

## Second wave

On 2026-12-26, after the first 31 were merged, the owner chose 15 more,
aimed at things QR libraries do not usually offer. They are in build
order, smaller first, built on one branch in the same way as the first
31.

| # | Feature | What it is | Record |
|---|---|---|---|
| 32 | Eco codes | The look that uses the least ink while still scanning with a safe margin | [ADR 0065](../adr/0065-eco-codes.md) |
| 33 | Fingerprint art | Colours and a pattern drawn from a hash of the payload, so a swapped code looks different | [ADR 0066](../adr/0066-fingerprint-art.md) |
| 34 | Tactile codes | Raised, 3D-printable codes with a braille label | [ADR 0067](../adr/0067-tactile-codes.md) |
| 35 | Compressed payloads | Text, JSON and contacts compressed with built-in dictionaries, with a fallback link | [ADR 0068](../adr/0068-compressed-payloads.md) |
| 36 | Sealed codes | A payload encrypted to one recipient's key | [ADR 0069](../adr/0069-sealed-codes.md) |
| 37 | Curved and angled codes | Codes pre-warped for bottles and cups, or stretched to look square on a floor | [ADR 0070](../adr/0070-curved-and-angled-codes.md) |
| 38 | Nested codes | A small code inside a big one: one link from far away, another up close | [ADR 0071](../adr/0071-nested-codes.md) |
| 39 | Scan doctor | Why a photo of a code fails, or how close it is to failing, and the fix | [ADR 0072](../adr/0072-scan-doctor.md) |
| 40 | Anchored overlays | A widget pinned onto the code in the live camera view | [ADR 0073](../adr/0073-anchored-overlays.md) |
| 41 | Sticker-swap warning | The scanner warns when a code seems pasted over another one | [ADR 0074](../adr/0074-sticker-swap-warning.md) |
| 42 | Phone handshake | Two phones scan each other's codes to exchange keys or contacts offline | [ADR 0075](../adr/0075-phone-handshake.md) |
| 43 | Data streams | A file sent from a screen to a camera as a looping series of codes | [ADR 0076](../adr/0076-data-streams.md) |
| 44 | Colour layers | Three codes in the red, green and blue channels, still one normal code in grey | [ADR 0077](../adr/0077-colour-layers.md) |
| 45 | Hidden watermark | A second, invisible message in the module shapes that only quail reads | [ADR 0078](../adr/0078-hidden-watermark.md) |
| 46 | Copy detection | A fine noise patch that tells an original print from a photocopy | [ADR 0079](../adr/0079-copy-detection.md) |

## Final round

Also on 2026-12-26 the owner chose a final 12, again aimed at things QR
libraries do not usually offer, built on the same branch as the second
wave and checked with it in one pull request.

| # | Feature | What it is | Record |
|---|---|---|---|
| 47 | Craft patterns | LEGO, cross-stitch and pixel-block plans of a code with a parts list | [ADR 0080](../adr/0080-craft-patterns.md) |
| 48 | Colour-in codes | A colouring page that becomes a working code once the marked cells are filled | [ADR 0081](../adr/0081-colour-in-codes.md) |
| 49 | Paper backup | A file printed across pages of codes with parity, restorable with a page lost | [ADR 0082](../adr/0082-paper-backup.md) |
| 50 | Phone test card | A printable chart that measures what a phone's camera can still read | [ADR 0083](../adr/0083-phone-test-card.md) |
| 51 | Shared-secret codes | A payload split into n codes where any k read it and fewer reveal nothing | [ADR 0084](../adr/0084-shared-secret-codes.md) |
| 52 | Overlay codes | Two transparent prints that look like noise alone and show a code stacked | [ADR 0085](../adr/0085-overlay-codes.md) |
| 53 | Invisible screen codes | Two flickering frames that look grey to people while a camera reads the code | [ADR 0086](../adr/0086-invisible-screen-codes.md) |
| 54 | Code restoration | A clean, exact replacement rebuilt from a photo of a damaged code | [ADR 0087](../adr/0087-code-restoration.md) |
| 55 | X-ray view | An annotated picture of a code's structure | [ADR 0088](../adr/0088-x-ray-view.md) |
| 56 | Code diff | Which modules changed between two versions of a code | [ADR 0089](../adr/0089-code-diff.md) |
| 57 | Sound twin | The payload as a short sound played with the code | [ADR 0090](../adr/0090-sound-twin.md) |
| 58 | Tiling patterns | Seamless fabric or wallpaper patterns where every tile is a readable code | [ADR 0091](../adr/0091-tiling-patterns.md) |

## Left for later

- Animated SVG and Lottie exports (ADR 0059): the shader's per-module
  effects would have to be rebuilt in those formats.
- Writing rMQR (ADR 0063): its corner and alignment patterns could not be
  checked against ISO/IEC 23941.
- Colour halftones in picture codes (ADR 0064).
- Publishing `quail_element` to npm (ADR 0061).

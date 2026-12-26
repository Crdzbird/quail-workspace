# Roadmap to 1.0

quail 1.0.0 is ready in the code but not published: the owner chose 31
features first (2026-12-26), so that quail is more than one more QR
library. Each lands on its own branch with a design record, tests, a
gallery page and a demo before it is merged. Done so far: logos the code
wraps (ADR 0031), the 1.0 API (ADR 0032), and fixing risky styles and
sizing prints (ADR 0033).

| # | Feature | What it is |
|---|---|---|
| 1 | Words carved into the code | A short label set in a font and cut into the modules like a logo |
| 2 | Display mode | Showing a code on a screen at full brightness, with a share sheet |
| 3 | Localized scanner UI | Scanner messages, hints and permission screens in several languages |
| 4 | Colour-blind checks | Contrast checks that also simulate the three common kinds of colour blindness |
| 5 | Auto zoom and torch | The scanner applying its own zoom and light hints |
| 6 | Smaller codes | A payload optimizer that finds the shortest encoding and reports the saving |
| 7 | Codes that fit the app | Theme colours and dark mode, and drawn icons picked from the payload |
| 8 | Accessible scanner | Spoken and haptic guidance from the reader's hints |
| 9 | Preset library | 50 or more curated, tested looks as named presets |
| 10 | More symbologies | Reading Data Matrix, Aztec and PDF417, opt-in |
| 11 | Batch scanning | Collecting many codes, removing duplicates, exporting a list |
| 12 | Scan from anywhere | Drag and drop, clipboard and the share sheet as code sources |
| 13 | Content actions | Open a link with a safety preview, join Wi-Fi, add a contact or event |
| 14 | Damage map | Which modules matter most, and a scratch simulator |
| 15 | Scan simulator | What still reads under blur, tilt, glare, dim light and distance |
| 16 | Payment and device codes | EMVCo merchant QR, Swiss QR-bill and Matter pairing codes |
| 17 | Custom shapes | Your own glyph as module or eye shape, checked against the envelope |
| 18 | Full exports | SVG and PDF exports with the logo and every brush the widget draws |
| 19 | Brand kit | A complete look made from a logo |
| 20 | Smart placement | The calmest spot on a poster or photo for a code, and its size there |
| 21 | Signed codes | Payloads signed by the generator and checked by the scanner |
| 22 | Rotating ticket codes | Payloads that change every few seconds, morphing between values |
| 23 | Split codes | Large payloads over up to 16 linked codes (structured append) |
| 24 | Maker exports | Merged outlines as SVG or DXF, and STL for 3D printing |
| 25 | CLI and label sheets | `quail_cli` turning a CSV into print-ready label sheets |
| 26 | Motion exports | Animations as animated SVG, GIF or Lottie |
| 27 | Code designer widget | A ready-made widget where users design a code with a live verdict |
| 28 | Web component | An npm `<quail-code>` element on the WebAssembly core |
| 29 | Print grading | Grading a photo of a printed code under ISO/IEC 15415 |
| 30 | Micro QR and rMQR | Generating and reading the small QR variants |
| 31 | Picture codes | A photo or illustration drawn into the modules (halftone) |

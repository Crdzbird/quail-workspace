# Roadmap to 1.0

quail 1.0.0 is ready in the code but not published: the owner chose 21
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
| 4 | Codes that fit the app | Theme colours and dark mode, and drawn icons picked from the payload |
| 5 | Accessible scanner | Spoken and haptic guidance from the reader's hints |
| 6 | More symbologies | Reading Data Matrix, Aztec and PDF417, opt-in |
| 7 | Batch scanning | Collecting many codes, removing duplicates, exporting a list |
| 8 | Damage map | Which modules matter most, and a scratch simulator |
| 9 | Scan simulator | What still reads under blur, tilt, glare, dim light and distance |
| 10 | Payment and device codes | EMVCo merchant QR, Swiss QR-bill and Matter pairing codes |
| 11 | Brand kit | A complete look made from a logo |
| 12 | Signed codes | Payloads signed by the generator and checked by the scanner |
| 13 | Rotating ticket codes | Payloads that change every few seconds, morphing between values |
| 14 | Split codes | Large payloads over up to 16 linked codes (structured append) |
| 15 | Maker exports | Merged outlines as SVG or DXF, and STL for 3D printing |
| 16 | CLI and label sheets | `quail_cli` turning a CSV into print-ready label sheets |
| 17 | Motion exports | Animations as animated SVG, GIF or Lottie |
| 18 | Web component | An npm `<quail-code>` element on the WebAssembly core |
| 19 | Print grading | Grading a photo of a printed code under ISO/IEC 15415 |
| 20 | Micro QR and rMQR | Generating and reading the small QR variants |
| 21 | Picture codes | A photo or illustration drawn into the modules (halftone) |

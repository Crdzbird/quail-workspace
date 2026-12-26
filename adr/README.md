# Architecture decision records

| ADR | Title | Status |
|---|---|---|
| [0001](0001-name-license-sdk.md) | Name, license and minimum SDK | Accepted |
| [0002](0002-native-build-and-prebuilts.md) | Native build tool and prebuilt binaries | Accepted |
| [0003](0003-decoder-backend.md) | Decoder backend and in-house matrix decoder scope | Accepted |
| [0004](0004-web-strategy.md) | Web strategy | Accepted |
| [0005](0005-determinism-and-encoder-rules.md) | Determinism and encoder interpretation rules | Accepted |
| [0006](0006-path-ir-format.md) | Path IR binary format and geometry determinism | Accepted |
| [0007](0007-png-and-rasterizing.md) | PNG output and rasterizing | Accepted |
| [0008](0008-reader-threading-and-frames.md) | Reader threading and frame transport | Accepted |
| [0009](0009-camera-strategy.md) | Camera strategy and platform matrix | Accepted |
| [0010](0010-default-reader-formats.md) | Default reader formats and their size cost | Accepted |
| [0011](0011-binary-size-budget.md) | Binary size budget per ABI | Accepted |
| [0012](0012-content-parsers-and-guard.md) | Content parsers, payload builders and ContentGuard | Accepted |
| 0013 | Micro QR, rMQR and structured append scope | Accepted in principle: phase 2 |
| 0014 | Go bridge | Accepted in principle: not in v1 |
| [0015](0015-logo-solver.md) | Logo solver and excavation | Accepted |
| [0016](0016-animation-and-render-caching.md) | Animation and render caching | Accepted |
| 0017 | quail_crypto sub-package (hashlib, cipherlib) | Open question to the owner |
| [0018](0018-reader-intelligence.md) | Reader intelligence: second chance, quality, geometry, corpus | Accepted |
| [0019](0019-frame-sources-and-package-layering.md) | Frame sources and scanner package layering | Accepted |
| [0020](0020-scanner-widget-and-controller.md) | Scanner widget, controller and lifecycle | Accepted |
| [0021](0021-silhouettes-backgrounds-and-padding.md) | Code silhouettes, shaped backgrounds, padding and matching scan windows | Accepted |
| [0022](0022-scannability-analyzer-and-safe-envelope.md) | Scannability analyzer, safe envelope and round-trip verifier | Accepted |
| [0023](0023-web-backend.md) | Web backend for the generator and the reader | Accepted |
| [0024](0024-seamless-silhouettes.md) | Seamless silhouettes | Accepted |
| [0025](0025-figures-bars-chains-palettes.md) | Codes inside figures, bar and chain modules, palette colours | Accepted |
| [0026](0026-ring-decoration.md) | Ring decoration around the symbol | Accepted |
| [0027](0027-random-looks-and-extensions.md) | Random looks, Dart extensions and a browser extension | Accepted |
| [0028](0028-ojo-findings.md) | Findings from ojo: rings inside the outline, gradients in SVG, padding and seeds of random looks, one return per shader | Accepted |
| [0029](0029-pattern-styles.md) | Pattern styles: spiroglyphic and related line art over the modules | Accepted |
| [0030](0030-finder-eye-shapes.md) | Finder eye shapes: squircle, flower, petals, dotted frames and leaf radii | Accepted |
| [0031](0031-embedded-logos.md) | Logos the code wraps | Accepted |
| [0032](0032-api-for-1-0.md) | The public API for 1.0 | Accepted |
| [0033](0033-auto-fix-and-print-check.md) | Fixing risky styles and sizing prints | Accepted |
| [0034](0034-words-carved-into-codes.md) | Words carved into codes | Accepted |
| [0035](0035-display-mode.md) | Display mode | Accepted |
| [0036](0036-localized-scanner.md) | Localized scanner | Accepted |
| [0037](0037-colour-blind-checks.md) | Colour-blind checks | Accepted |
| [0038](0038-auto-zoom-and-torch.md) | Auto zoom and torch | Accepted |
| [0039](0039-smaller-codes.md) | Smaller codes | Accepted |
| [0040](0040-codes-that-fit-the-app.md) | Codes that fit the app | Accepted |
| [0041](0041-accessible-scanner.md) | Accessible scanner | Accepted |
| [0042](0042-preset-library.md) | Preset library | Accepted |
| [0043](0043-more-symbologies.md) | More symbologies | Accepted |
| [0044](0044-batch-scanning.md) | Batch scanning | Accepted |
| [0045](0045-scan-from-anywhere.md) | Scan from anywhere | Accepted |
| [0046](0046-content-actions.md) | Content actions | Accepted |
| [0047](0047-damage-map.md) | Damage map | Accepted |
| [0048](0048-scan-simulator.md) | Scan simulator | Accepted |
| [0049](0049-payment-and-device-codes.md) | Payment and device codes | Accepted |
| [0050](0050-custom-shapes.md) | Custom shapes | Accepted |
| [0051](0051-full-exports.md) | Full exports | Accepted |
| [0052](0052-brand-kit.md) | Brand kit | Accepted |
| [0053](0053-smart-placement.md) | Smart placement | Accepted |
| [0054](0054-signed-codes.md) | Signed codes | Accepted |
| [0055](0055-rotating-ticket-codes.md) | Rotating ticket codes | Accepted |
| [0056](0056-split-codes.md) | Split codes | Accepted |
| [0057](0057-maker-exports.md) | Maker exports | Accepted |
| [0058](0058-label-sheets.md) | Label sheets | Accepted |
| [0059](0059-motion-exports.md) | Motion exports | Accepted |
| [0060](0060-code-designer.md) | Code designer | Accepted |
| [0061](0061-web-component.md) | Web component | Accepted |
| [0062](0062-print-grading.md) | Print grading | Accepted |
| [0063](0063-micro-qr-and-rmqr.md) | Micro QR and rMQR | Accepted |
| [0064](0064-picture-codes.md) | Picture codes | Accepted |
| [0065](0065-eco-codes.md) | Eco codes | Accepted |
| [0066](0066-fingerprint-art.md) | Fingerprint art | Accepted |
| [0067](0067-tactile-codes.md) | Tactile codes | Accepted |
| [0068](0068-compressed-payloads.md) | Compressed payloads | Accepted |
| [0069](0069-sealed-codes.md) | Sealed codes | Accepted |
| [0070](0070-curved-and-angled-codes.md) | Curved and angled codes | Accepted |
| [0071](0071-nested-codes.md) | Nested codes | Accepted |
| [0072](0072-scan-doctor.md) | Scan doctor | Accepted |
| [0073](0073-anchored-overlays.md) | Anchored overlays | Accepted |
| [0074](0074-sticker-swap-warning.md) | Sticker-swap warning | Accepted |
| [0075](0075-phone-handshake.md) | Phone handshake | Accepted |
| [0076](0076-data-streams.md) | Data streams | Accepted |
| [0077](0077-colour-layers.md) | Colour layers | Accepted |
| [0078](0078-hidden-watermark.md) | Hidden watermark | Accepted |
| [0079](0079-copy-detection.md) | Copy detection | Accepted |
| [0080](0080-craft-patterns.md) | Craft patterns | Accepted |
| [0081](0081-colour-in-codes.md) | Colour-in codes | Accepted |
| [0082](0082-paper-backup.md) | Paper backup | Accepted |
| [0083](0083-phone-test-card.md) | Phone test card | Accepted |
| [0084](0084-shared-secret-codes.md) | Shared-secret codes | Accepted |
| [0085](0085-overlay-codes.md) | Overlay codes | Accepted |
| [0086](0086-invisible-screen-codes.md) | Invisible screen codes | Accepted |
| [0087](0087-code-restoration.md) | Code restoration | Accepted |
| [0088](0088-x-ray-view.md) | X-ray view | Accepted |
| [0089](0089-code-diff.md) | Code diff | Accepted |
| [0090](0090-sound-twin.md) | Sound twin | Accepted |
| [0091](0091-tiling-patterns.md) | Tiling patterns | Accepted |

Measurements recorded so far (M0, release builds, QR-only reader, `-O3`):

| Target | libquail size | Exports |
|---|---|---|
| Android arm64-v8a | 635,264 bytes | 3 (`qr_*`) |
| Android armeabi-v7a | 519,796 bytes | 3 |
| Android x86_64 | 663,664 bytes | 3 |
| iOS arm64 (device, not yet stripped) | 440,000 bytes | 3 |
| macOS arm64 (dart test build) | 451,152 bytes | 3 |
| Web `quail.wasm` (`-Os`) | 347,785 bytes, 201,042 gzip -9 | n/a |

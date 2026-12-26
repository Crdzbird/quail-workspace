# quail C ABI

The C ABI in `quail/src/c_api/quail.h` is what the Dart package, the WASM
build and any future wrapper (React, Vue, Svelte, Go) call. ABI version 0.17.

## Rules

- Call `qr_abi_version()` first. It returns `(major << 16) | minor`; refuse
  a library whose major differs from the one you were written against.
- Every fallible function returns an `int32_t` status: `QR_OK` (0) or a
  `QR_ERR_*` code. `qr_status_message(status)` returns a static English
  description and never returns NULL.
- No C++ exception crosses the boundary; an internal failure becomes
  `QR_ERR_INTERNAL` and an allocation failure `QR_ERR_OUT_OF_MEMORY`.
- Options structs start with `uint32_t struct_size`; set it to
  `sizeof(the struct)`. The library rejects smaller sizes, so new fields can
  be appended without breaking old callers.
- Inputs are UTF-8 or explicit byte buffers with lengths. Nothing reads past
  the length you pass, and text is never assumed to be NUL-terminated.
- Results the library allocates come back as an opaque `qr_buffer*`. Read it
  with `qr_buffer_data` and `qr_buffer_size`, then free it exactly once with
  `qr_buffer_free`. Everything else is caller-owned.
- Functions are thread-safe for independent inputs; buffers are immutable.

## Functions

| Function | Purpose |
|---|---|
| `qr_encode` | Text or bytes to modules (one byte each, row-major) |
| `qr_geometry_build` | Version plus modules plus `qr_geometry_options` to path IR |
| `qr_export_svg` | Path IR to an SVG document |
| `qr_export_pdf` | Path IR to a one-page PDF |
| `qr_rasterize` | Path IR to an 8-bit grayscale image |
| `qr_roles` | Role, group, codeword and bit of every module of a version |
| `qr_logo_solve` | Logo placement against the Reed-Solomon budget (ADR 0015) |
| `qr_read` | Every symbol in a `qr_frame` with `qr_read_options` (ADR 0008) |
| `qr_measure` | Sharpness, contrast, brightness and glare of a `qr_frame` (ADR 0018) |
| `qr_analyze` | Scannability of a path IR built from a symbol (ADR 0022) |
| `qr_envelope_check` | Whether `qr_geometry_options` lie inside the safe envelope (ADR 0022) |
| `qr_status_message`, `qr_buffer_*`, `qr_abi_version`, `qr_has_reader` | Support |

The path IR layout is specified in [ADR 0006](../adr/0006-path-ir-format.md).

## Reading

`qr_read` validates the frame before touching its pixels: width and height
1 to 8192, at most 33,554,432 pixels, a row stride of at least one row,
`length` covering `row_stride * (height - 1)` plus one row, rotation 0, 90,
180 or 270 and a crop inside the frame. Invalid frames or options return
`QR_ERR_INVALID_ARGUMENT`; Micro QR and rMQR return `QR_ERR_UNSUPPORTED`
until phase 2; formats not compiled in return `QR_ERR_FORMAT_NOT_COMPILED`
(10). Finding nothing is `QR_OK` with zero results.

The result buffer is little-endian: `u32` magic `0x31525251` ("QRR1"),
`u32` count (0 to 16), then for each symbol:

| Field | Type |
|---|---|
| error (0 none, 1 format, 2 checksum, 3 unsupported) | `i32` |
| version (-1 unknown), level (0 L to 3 H, -1), mask (-1) | 3 x `i32` |
| unused error correction in thousandths (-1 unknown) | `i32` |
| orientation in degrees | `i32` |
| flags (1 mirrored, 2 inverted, 4 has ECI, 8 reader init) | `u32` |
| content type (0 text, 1 binary, 2 mixed, 3 GS1, 4 ISO 15434, 5 unknown ECI) | `i32` |
| sequence size and index (-1 when not structured append) | 2 x `i32` |
| corners x, y for top left, top right, bottom right, bottom left, in source pixels | 8 x `i32` |
| format name, symbology identifier, sequence id, text, raw bytes, ECI bytes, error message | 7 x (`u32` length, bytes) |

Corners are mapped back through the crop and rotation to the frame the
caller passed. Flag 16 marks a symbol decoded by the second chance (ADR
0018), which runs when `second_chance` is 1 and the zxing-cpp passes
decoded fewer than `max_symbols` symbols. `hint_hidden` (at most 31,329 bytes, one per module of
the expected symbol) marks modules a logo hides; the second chance
corrects their codewords as erasures.

## Typical flow

```c
qr_encode_options eo = { .struct_size = sizeof eo, .ecc = 1,
                         .min_version = 1, .max_version = 40, .mask = -1,
                         .boost_ecc = 1 };
qr_encode_info info = { .struct_size = sizeof info };
uint8_t modules[177 * 177];
if (qr_encode(text, text_len, &eo, modules, sizeof modules, &info) != QR_OK) {
  /* report qr_status_message(status) */
}
qr_geometry_options go = { .struct_size = sizeof go, .quiet_zone = 4,
                           .data = { .shape = 5, .scale = 1024, .radius = 512 },
                           .timing_as_data = 1 };
qr_buffer* ir = NULL;
qr_geometry_build(info.version, modules, info.size * info.size, &go, &ir);
qr_export_options xo = { .struct_size = sizeof xo, .module_points = 8,
                         .background = { 255, 255, 255, 255 } };
for (int i = 0; i < 8; ++i) xo.fills[i] = (qr_rgba){ 0, 0, 0, 255 };
qr_buffer* svg = NULL;
qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &xo, &svg);
/* use qr_buffer_data(svg), qr_buffer_size(svg) */
qr_buffer_free(svg);
qr_buffer_free(ir);
```

## Dart notes

The Dart bindings are written by hand instead of generated with ffigen,
because generated files break the project's 100-line and no-comment rules.
Since M10 (ADR 0023) every call goes through `CoreCalls`
(`quail/lib/src/core/`): `ffi_calls.dart` binds the functions with
`@Native` and integer addresses, `wasm_calls.dart` calls the Emscripten
module. Structs are written through layout tables (`structs_*.dart`) that
compute offsets for 8-byte or 4-byte pointers; `layout_dump` checks them
against the compiler on every target. `test/src/native/bindings_test.dart`
fails if any `QR_API` function lacks a binding. Results are copied once into Dart
memory and freed at once: `Isolate.exit` transfers external typed data
without copying while the exiting isolate frees it, so finalizer-backed
results would be unsafe to return from `Isolate.run`.

## Silhouettes (0.7, ADR 0021)

`qr_geometry_options` gained, at its end:

- `silhouette`: 0 square, 1 circle, 2 rounded square, 3 squircle, 4
  polygon. Every outline but 0 fills the band between the quiet zone and
  the outline with decoration modules lying wholly inside it.
- `silhouette_param`: rounded square corner radius in thousandths of half
  the side (0 to 1000), squircle exponent (4, 6 or 8), otherwise 0.
- `silhouette_points` and `silhouette_point_count`: a polygon's vertices,
  x, y pairs in the unit square at 65536 per side, 3 to 512 of them. The
  outline must be able to contain the code (one centred on the unit
  square), or the build fails with `QR_ERR_INVALID_ARGUMENT`.
- `silhouette_fit`: 0 the outline contains the symbol and one module of
  quiet zone, 1 the whole quiet zone.
- `outer_padding`: 0 to 16 empty modules around the outline.

The path IR then carries the outline as layer role 7. It is never filled
as code; readers that do not know the role can skip it. `qr_export_options`
gained `background_shape`: 0 fills the outline (the rectangle when the IR
has none), 1 always the rectangle.

## Scannability (0.8, ADR 0022)

`qr_analyze` takes the version, ECC level and modules of a symbol, the
excavation mask it was built with (or NULL) and its path IR. It fills a
`qr_analysis`: a score from 0 to 100, a verdict (0 ok, 1 risky, 2
failing), risk flags, the count of wrong and hidden data modules, and
seven `qr_check`s (codewords, finders, timing, alignment, format, quiet
zone, ink), each with its value, ideal, warn and fail thresholds and a
margin from 0 to 1000. Values are permille except format (a count). The
geometry is rasterized at 8 pixels per module, binarized against a local
mean and measured both sharp and blurred. Measured through `QrAnalyzer`
on an Apple M3 Max (p50 of 21 runs, geometry prebuilt): 1.7 ms at version
2, 6.8 ms at 10, 81 ms at 25 and 53 ms at 40, so apps should analyze off
the UI isolate (`QrAnalyzer.analyzeInBackground`).

`qr_envelope_check` takes `qr_geometry_options` and a `qr_envelope_input`
(logo fit, contrast and module pixels times 1000, inverted, unmeasured
brush) and stores the violated bounds as bits. A zero contrast or module
size skips that bound. The bounds are listed in
[safe-envelope.md](safe-envelope.md).

## WebAssembly (ADR 0023)

`tool/build_wasm.sh` exports every `QR_API` function of this header from
`quail.wasm` with a leading underscore, plus `malloc` and `free`, and the
heap views `HEAPU8`, `HEAP32`, `HEAPU32` and `HEAPF64` (replaced on memory
growth, so read them again after each allocation). Pointers are 4 bytes;
`int64_t` parameters and results are JS `BigInt`. The JS glue uses no
`eval`, no `new Function` and no `TextEncoder`, so a wrapper in another
framework can load it under a strict Content Security Policy that allows
`'wasm-unsafe-eval'`. Struct offsets for wasm32 are in
`quail/test/fixtures/layout/c_layout_wasm32.json`.

## Seamless silhouettes (0.9, ADR 0024)

`silhouette_fit` 2 makes decoration run up to the symbol, so the outline
reads as one shape of modules. The outline contains the symbol and one
module around it; the cells of that ring along the outer sides of the
three finder patterns stay light. `quiet_zone` is ignored for this fit.
No struct changed; only the accepted values of `silhouette_fit`. The
decoration of a seamless code is in path IR layer role 8
(`decorationEdge`): draw it with the decoration fill, clipped to the
outline (role 7). The SVG and PDF exports and `qr_rasterize` already do.

## Figures, bars and chains (0.10, ADR 0025)

`silhouette_placement` is appended to `qr_geometry_options`: 0 centres the
symbol in the outline (as before), 1 places it at the outline's widest
spot, so any figure works, including ones whose centre is outside them.
The core searches the outline on a 128 by 128 grid for the largest square
of cells whose corners are all inside, then the smallest canvas whose
outline holds the symbol and the ring the fit needs inside that square.
The square outline ignores the field. When the symbol is placed this way
the path IR header flags (`u16` at offset 6) set bit 1 (value 2), and
the header stores the symbol's top-left
module as two `u16` at offsets 28 and 30; otherwise the symbol is centred
as before.

`qr_module_style.shape` accepts four more values: 6 horizontal bars, 7
vertical bars, 8 chain (dots joined to dark diagonal neighbours) and 9
full chain (also joined to row and column neighbours). A bar is one
rounded rectangle per run with corner radius `min(radius, scale / 2)`.
Chain layers overlap themselves, so the path IR layer entry stores flags
in the `u16` at +2: bit 0 means fill with the non-zero rule instead of
even-odd. SVG writes `fill-rule="nonzero"`, PDF uses `f` instead of `f*`,
and `qr_rasterize` follows the flag.

## Ring decoration (0.11, ADR 0026)

Two fields are appended to `qr_geometry_options`. `decoration_pattern` 1
fills the outline around the symbol with rings one module apart, broken
into seeded dashes with round ends, instead of decoration modules (0).
The dashes keep the area the fit protects free (the symbol and one module
for fits 0 and 2, the quiet zone for fit 1) and are cut at the outline.
`ring_band` (0 to 32) grows the outline so a circle holds at least that
many full rings beyond the corners of the protected square. Rings are in
path IR layer role 8 (`decorationEdge`), clipped to the outline like the
seamless decoration of 0.9. The dash width is the data style's `scale`.
They have no effect for outline 0, though `ring_band` must still be 0 to
32.

## Palette colours (0.12, ADR 0025)

`palette_size` (1 to 16; 0 off) in `qr_geometry_options` gives each data
and decoration subpath a palette slot, stored in its path IR group id and
picked by a hash of `palette_seed` and the subpath's first point. Layers
with slots set bit 1 of the path IR layer flags (the `u16` at +2 of the
layer entry). `palette` and `palette_length` (0 to 16) in
`qr_export_options` colour those layers: a subpath with group id g takes
entry g % palette_length. Without a palette the per-layer fills apply as
before. Slots never change the shapes, so `qr_rasterize` draws the same
image either way.

## Linear gradients in exports (0.13, ADR 0028)

Five fields are appended to `qr_export_options`. `gradient_length` 2 to
16 (0 off) colours from `gradient_colors`, at `gradient_stops` (0 to
65536, never decreasing; NULL spaces them evenly), fill every layer role
whose bit is set in `gradient_roles` (roles 0 to 6; the decoration edge
counts as decoration) instead of its entry in `fills`. Palette layers keep
the palette when one is given. `gradient_angle` is in 1/65536 of a turn
(0 left to right, 16384 top to bottom); the gradient runs through the
centre of the canvas from the centre minus (width / 2 cos, height / 2 sin)
to the centre plus them, as quail_flutter lays a gradient brush across a
code. The SVG writes one `<linearGradient>` in user space; the PDF fills
those layers with the first colour. Zero-initialised callers get the
exports of 0.12.

Also in 0.13: ring dashes (0.11) now end where their round ends would
cross the outline, not where their centre line does, and the polygon
outline test no longer overflows on canvases wider than about 45 modules.

## Patterns (0.14, ADR 0029)

Five fields are appended to `qr_geometry_options`. `pattern_style` 1 to 7
(spiral, concentric circles, wave lines, rosette, mandala, op art,
halftone dots; 0 off) replaces the module shapes of the data, timing and
decoration masks with ribbons, one per line of the style, or one circle
per dot. `pattern_pitch` is the distance between lines or dots in units
(256 to 1024, a quarter module to one module; ignored with style 0).
`pattern_light` and `pattern_dark` (0 to 1200) are the ribbon width over
light and dark modules in thousandths of the pitch; 1000 or more closes
the ribbons over dark modules. `pattern_finders` 1 runs the pattern
through the light rings of finder patterns, 0 keeps them solid. Any other
value is `QR_ERR_INVALID_ARGUMENT`. Pattern layers fill with the non-zero
rule. Hidden modules get no ribbon. `qr_envelope_check` reports a pattern
outside the safe envelope as a data shape violation. Zero-initialised
callers get the geometry of 0.13.

## Eye shapes (0.15, ADR 0030)

`qr_eye_style.shape` accepts four more values: 5 squircle (|x|^6 + |y|^6
inside the square, frames and balls), 6 flower (eight shallow lobes, balls
only), 7 petals (four lobes, balls only) and 8 dotted (one round dot of
half a module radius per ring module, frames only). A ball-only shape as a
frame or a dotted ball is `QR_ERR_INVALID_ARGUMENT`, as a diamond frame
always was. Each outline is a polygon walked with the fixed-point sine
table (128 points for a squircle, 256 for flower and petals), so the path
IR is the same on every platform. A leaf, rounded on the two corners on
the diagonal to the code's centre, needs no new value: shape 1 with the
top-left and bottom-right radii set and `mirror` 1. Zero-initialised
callers get the geometry of 0.14.

## 0.16

`qr_spike_decode_gray8`, the reader of the M0 spike, is gone; use `qr_read`.

## 0.17

`qr_logo_options` gains `artwork`, `artwork_width` and `artwork_height`
(ADR 0031): a row-major grid of 1 to 512 cells a side laid over the logo's
box, non-zero where the artwork shows. With it, only modules within
`padding` of a visible cell inside the shape are excavated, and the
largest size is searched for that excavation. A NULL grid with both sizes
0 excavates the whole shape, as before; any other mix is
`QR_ERR_INVALID_ARGUMENT`.

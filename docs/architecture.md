# Architecture

For whoever changes quail next. It says what each part is for, how data flows
through it and which rules hold everywhere.

## The layers

```
quail_gallery, quail_extension        apps
quail_camera                          camera frames
quail_flutter                         widgets, painting, animation, scanner UI
quail_web                             the core's web files
quail (lib/)                          headless Dart API
quail (src/c_api/quail.h)             C ABI
quail (src/)                          C++20 core
third_party/zxing-cpp                 primary QR decoder, reader builds only
```

Each layer uses only the ones below it. `quail` does not know Flutter, and
the core does not know Dart.

## Drawing a code

```
text    src/encoder    segments, versions, Reed-Solomon, mask
        src/roles      what each module is: finder, timing, data and bit
        src/solver     which modules a logo may cover
        src/geometry   shapes in integer units, 1024 per module
IR      path_ir.cpp    one byte buffer with every layer's path (ADR 0006)
```

The path IR is the hub. Dart reads it once and keeps it; from it come
Flutter paths (`quail_flutter/lib/src/scene/layer_path.dart`), SVG and PDF
(`src/export`), pixels (`src/raster`) and the scannability analysis
(`src/analyzer`), which measures a raster of the code.

Inside `src/geometry`:

| File | Job |
|---|---|
| `builder` | Places the symbol, then assembles the layers |
| `canvas` | Decides which cells are dark: modules and decoration |
| `module_shapes`, `contours`, `linked_modules` | Cells to shapes |
| `eyes` | Finder and alignment patterns |
| `pattern_styles`, `ribbon`, `pattern_canvas` | Line patterns: the curves, curves to ribbons, the darkness under them |
| `rings`, `silhouette*` | Decoration rings; outlines, what they contain and where the symbol fits |
| `shapes`, `path`, `fixed_trig` | Circles and rectangles, the path type, integer sine |

In Flutter, `QuailCode` builds a `QuailScene` (paths and sizes) when the
data, options, style or logo change, on a background isolate for long
payloads, and only fills those paths when it repaints.

## Reading a code

```
FrameSource          camera or image, pixels stay as the platform gives them
QuailReader          a worker isolate (Web Worker on the web), newest frame wins
QrReadPipeline       passes from cheap to thorough, stops at the first hit
src/reader           zxing-cpp, then the second chance for styled codes
ContentParser        link, Wi-Fi, contact, payment
ContentGuard         what looks dangerous
```

The second chance (`second_chance.cpp`, ADR 0018) finds ring-with-a-dot
shapes of any style in a binary image and decodes the grid between them. It
runs only when zxing-cpp found nothing, which is most camera frames, so its
speed matters more than its elegance.

## Rules that hold everywhere

- **Same input, same bytes.** Geometry, raster and export use integers only.
  A change of output is a decision: it needs an ADR and new goldens.
- **No exception crosses the C ABI.** Every function runs inside `Guard` and
  returns a status.
- **The library owns what it returns.** Results are `qr_buffer`s; Dart copies
  them once and frees them.
- **Structs carry their size** and are described twice: in `quail.h` and in
  `lib/src/core/structs_*.dart`. `layout_dump` compares the two.
- **Two backends, one seam.** `CoreCalls` is implemented with `dart:ffi` on
  native targets and with WebAssembly in browsers (ADR 0023).
- **File names are unique** across `src/`: MSVC writes every object into one
  folder.

## Changing things

| To | Touch |
|---|---|
| Add a module shape | `ModuleShape` in `style.h` and Dart, `module_shapes.cpp`, the safe envelope |
| Add a line pattern | `PatternStyle`, one function in `pattern_styles.cpp` |
| Add an option to the C ABI | The end of the struct in `quail.h`, `structs_*.dart`, the ABI minor, `docs/c-abi.md` |
| Update zxing-cpp | `quail/third_party/zxing-cpp/README.md` has the steps |
| Make something faster | `core_digest` before and after must print the same text; `core_bench` times it |

`core_digest` and `core_bench` are built with the native tests:

```bash
cmake -S quail/native_test -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
```

```bash
ninja -C build/native core_digest core_bench
```

Then run `tool/verify.sh`.

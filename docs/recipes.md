# Recipes

Ready-made looks built from `QuailCode` options. Each one is a function in
`quail_gallery/lib/src/recipes`, shown on the gallery's Recipes tab, and
`quail_gallery/test/src/recipes_test.dart` paints each one and reads it
back. Copy a function and change the colours, shapes or logo.

## Chain modules with a gradient

`ModuleShape.chain` joins each dark module to its dark diagonal
neighbours; `ModuleShape.chainFull` also joins row and column neighbours.
Chains stay inside the safe envelope at a scale from 0.6 to 0.8; 0.6 is the thinnest. Leaving
one corner of the finder frame square points the eyes at the code (eyes
are mirrored by default).

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Chain modules with a purple-to-crimson gradient and rounded eyes whose
/// inner corner stays sharp.
QuailCode purpleChain(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.chain, scale: 0.6),
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(topLeft: 1.5, topRight: 1.5, bottomLeft: 1.5),
    ),
    finderBall: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(
        topLeft: 0.75,
        topRight: 0.75,
        bottomRight: 0.75,
        bottomLeft: 0.75,
      ),
    ),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  brushes: const QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF4A148C), Color(0xFFC2185B)],
    ),
  ),
);
```

## Bars on a gradient with a logo

`ModuleShape.barsHorizontal` (or `barsVertical`) draws each run of dark
modules as one pill; a radius of half the scale rounds the ends. Light
modules on a dark gradient need a scanner that tries inverted codes
(zxing-cpp with its default options does; the recipe test reads it that
way), and sit outside the safe envelope.
`QrLogo.share(0.25)` makes the logo a quarter of the code's width; the
widget picks the smallest version where a logo that big fits.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// White pill bars and round eyes on a purple-to-orange gradient, with a
/// logo a quarter of the code's width in the middle.
QuailCode barsOnGradient(String data, ImageProvider logo) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(
      shape: ModuleShape.barsHorizontal,
      scale: 0.8,
      radius: 0.4,
    ),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
  background: const QuailBackground(
    brush: LinearGradientBrush(
      colors: [Color(0xFF7B1FA2), Color(0xFFD81B60), Color(0xFFF57C00)],
    ),
    cornerRadius: 3,
  ),
  logo: QuailLogo(
    image: logo,
    spec: const QrLogo.share(
      0.25,
      shape: LogoShape.roundedRect,
      cornerRadius: 0.25,
    ),
  ),
);
```

## Dots in a palette on a dark background

`QrStyle.paletteSize` gives each module one of that many slots, and a
`PaletteBrush` paints slot s with its colour s % length, so each dot takes
one of a few colours. The contrast guard and the analyzer judge the
palette's darkest colour against the background. SVG and PDF exports take
the same colours through `QrExportOptions.palette`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _gold = SolidBrush(Color(0xFFFFC107));

/// Dots in a warm palette (each dot one of four colours, ADR 0025) and
/// round gold eyes on a night background.
QuailCode goldDots(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
    paletteSize: 4,
  ),
  brushes: const QuailBrushes(
    foreground: PaletteBrush([
      Color(0xFFFFC107),
      Color(0xFFFFB74D),
      Color(0xFFFB8C00),
      Color(0xFFFFE0B2),
    ]),
    layers: {
      LayerRole.finderFrame: _gold,
      LayerRole.finderBall: _gold,
      LayerRole.alignmentFrame: _gold,
      LayerRole.alignmentBall: _gold,
    },
  ),
  background: const QuailBackground(brush: SolidBrush(Color(0xFF1A1A2E))),
);
```

## A round badge with rings

`DecorationPattern.rings` fills the outline around the code with dashed
rings one module apart instead of modules; `ringBand` (default 4) sets
how many full rings surround it, and the dash width is the data style's
`scale`. The code in the middle stays an ordinary QR code, so any scanner
that reads inverted codes opens it. Round codes made only of rings (the
Kik, WeChat or App Clip codes) are other formats that only their own apps
read; quail draws QR codes.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A round badge: white dashed rings around the code in a dark circle
/// (ADR 0026), round eyes and a round logo in the middle. A real QR code,
/// so any scanner that reads inverted codes opens it.
QuailCode roundBadge(String data, ImageProvider logo) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(
      shape: ModuleShape.barsHorizontal,
      scale: 0.6,
      radius: 0.3,
    ),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    decoration: DecorationPattern.rings,
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
  background: const QuailBackground(brush: SolidBrush(Color(0xFF333333))),
  logo: QuailLogo(
    image: logo,
    spec: const QrLogo.share(0.25, shape: LogoShape.circle),
  ),
);
```

## A spiroglyph

`QrStyle.pattern` (ADR 0029) draws the code as lines instead of squares:
each line of the pattern is a ribbon, a hairline over light modules and
wide enough to close over dark ones. `QrPatternStyle.spiral` is one line
from the centre, like a spiroglyph; concentric circles, wave lines, a
guilloche rosette, a mandala, op art and halftone dots work the same way.
The defaults (a quarter module between lines) are inside the safe
envelope with solid finders; patterns inside dark modules
(`dark` under 1) look closer to a classic spiroglyph but are outside it.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A spiroglyph (ADR 0029): one spiral line from the centre of a round
/// code, a hairline over light modules and wide enough to close over dark
/// ones, with rounded eyes kept solid so every scanner finds them.
QuailCode spiroglyph(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    pattern: QrPattern(style: QrPatternStyle.spiral),
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(
        topLeft: 1.5,
        topRight: 1.5,
        bottomRight: 1.5,
        bottomLeft: 1.5,
      ),
    ),
    finderBall: EyeStyle(shape: EyeShape.circle),
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFF1B2A49))),
  background: const QuailBackground(brush: SolidBrush(Color(0xFFF7F1E3))),
);
```

## Random looks

`'text'.randomLook(seed: 7)` (package `quail`) or
`'text'.toRandomQuailCode(seed: 7)` (package `quail_flutter`) picks the
module shape, eyes, outline, decoration, colours and, with a logo, its
shape and size. The same text, seed and options give the same look on
every platform. By default every look stays inside the safe envelope and
is re-rolled until the analyzer says ok; `QrRandomSafety.anything` lets it
pick anything and reports the verdict. Half of the looks get a pattern;
`patterns: []` turns them off and `patterns: [QrPatternStyle.spiral]`
always draws one. Pin a part by giving one choice:

```dart
'https://example.com'.toRandomQuailCode(
  seed: 7,
  options: QrRandomOptions(
    moduleShapes: [ModuleShape.chain],
    outlines: [QrSilhouette.heart],
    colors: QrRandomColors(hues: (from: 260, to: 320)),
  ),
  logo: AssetImage('assets/logo.png'),
)
```

The gallery's Random tab shows the call for every look it draws, and the
browser extension (`quail_extension`) makes one for the page you are on.

## Sizing a logo

- `QrLogo(width: 7, height: 7)` asks for 7 modules. On a short payload the
  code may be too small to hold it; the widget then raises the error
  correction level and, if it still does not fit, shrinks the logo.
- `QrLogo.share(0.25)` asks for a quarter of the code's width and keeps
  it: the widget tries larger versions until it fits. At level H a version
  3 code holds 13.8% of its width, version 5 21.6%, version 6 29.3%, and
  the largest codes about a third (ADR 0015 amendment).

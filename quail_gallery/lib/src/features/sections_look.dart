import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/display_demo.dart';
import 'package:quail_gallery/src/features/export_demo.dart';
import 'package:quail_gallery/src/features/feature_section.dart';
import 'package:quail_gallery/src/features/glyphs_demo.dart';
import 'package:quail_gallery/src/features/presets_demo.dart';
import 'package:quail_gallery/src/features/smaller_demo.dart';
import 'package:quail_gallery/src/features/strings_demo.dart';
import 'package:quail_gallery/src/features/theme_demo.dart';
import 'package:quail_gallery/src/features/vision_demo.dart';

/// Sections of the features about how codes look and read, 2 to 9.
List<Widget> lookSections() => [
  featureSection(
    2,
    'Display mode',
    'QuailDisplay shows a code to be scanned from a screen; codePng gives '
        'the PNG for a share sheet.',
    displayDemo(),
  ),
  featureSection(
    3,
    'Localized scanner',
    'The scanner follows the app language: English, Spanish, French, '
        'German, Portuguese and Italian, with every line overridable.',
    stringsDemo(),
  ),
  featureSection(
    4,
    'Colour-blind checks',
    'colorVisionContrast gives the worst contrast for typical vision, '
        'protanopia, deuteranopia and tritanopia: this red reads for most '
        'people, but falls under 3:1 without red cones.',
    visionDemo(),
  ),
  featureSection(
    5,
    'Auto zoom and torch',
    'With QrHintPolicy(autoZoom: true, autoTorch: true) the scanner zooms '
        'in on small codes and lights dim ones by itself. Try it on the '
        'Scanner tab, which turns both on.',
    const SizedBox.shrink(),
  ),
  featureSection(
    6,
    'Smaller codes',
    'QrPayloadOptimizer writes a payload the cheapest way with the same '
        'meaning, so the code needs fewer modules or holds more error '
        'correction.',
    smallerDemo(),
  ),
  featureSection(
    7,
    'Codes that fit the app',
    "QuailTheme gives every code an app's colours with safe contrast, on "
        'a light plate in dark themes; QuailLogo.forContent draws the icon '
        'of what a code holds.',
    themeDemo(),
  ),
  featureSection(
    8,
    'Accessible scanner',
    'With a screen reader on, the scanner speaks its hints, such as '
        '"Move closer" or "More light needed", in the app language, with '
        'a light tick; ScannerFeedback(speakHints:) forces it on or off.',
    const SizedBox.shrink(),
  ),
  featureSection(
    9,
    'Preset library',
    'QrPresets: ten shapes in five palettes, each inside the safe envelope '
        'with at least 4.5:1 contrast and read back by the tests.',
    presetsDemo(),
  ),
  featureSection(
    17,
    'Custom shapes',
    'QrGlyph takes your own module and finder ball shapes, from polygons '
        'or a Flutter Path; check() says whether each keeps enough ink, a '
        'filled centre and its cell, and glyphSvg exports the result.',
    glyphsDemo(),
  ),
  featureSection(
    18,
    'Full exports',
    'codeSvg and codePdf write what QuailCode draws: background, every '
        'layer in its brush with gradients as real gradients, and the logo '
        'embedded with its clip and tint.',
    const ExportDemo(),
  ),
];

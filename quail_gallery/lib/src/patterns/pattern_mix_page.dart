import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';
import 'package:quail_gallery/src/patterns/pattern_mix_colours.dart';
import 'package:quail_gallery/src/patterns/pattern_mix_shapes.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';
import 'package:quail_gallery/src/showcase/sections.dart';

/// One code with everything at once: halftone dots in a palette, a round
/// seamless outline with rings, a gradient page and a logo.
QuailCode allTogether() => const QuailCode(
  data: 'https://example.com/mix/all',
  style: QrStyle(
    pattern: QrPattern(style: QrPatternStyle.halftone, pitch: 1 / 3),
    finderFrame: roundedFrame,
    finderBall: circleBall,
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    decoration: DecorationPattern.rings,
    paletteSize: 3,
  ),
  brushes: QuailBrushes(
    foreground: PaletteBrush([
      Color(0xFF1A237E),
      Color(0xFF6A1B9A),
      Color(0xFF00695C),
    ]),
  ),
  background: QuailBackground(
    brush: RadialGradientBrush(colors: [Color(0xFFFFFFFF), Color(0xFFE0F2F1)]),
  ),
  logo: QuailLogo(
    image: AssetImage('assets/logo.png'),
    spec: QrLogo.share(0.2, shape: LogoShape.circle),
  ),
);

/// Patterns combined with outlines, figures, rings, padding, eyes,
/// gradients, palettes, colours per role, dark pages and logos.
Widget patternMixPage() => sectionedPage([
  gallerySection(
    'Outlines, figures and rings',
    'The pattern runs over the decoration up to the outline; rings stay '
        'rings around a patterned code.',
    [
      for (final MapEntry(key: name, value: style)
          in patternShapeMixes().entries)
        labelledCode(
          name,
          QuailCode(
            data: 'https://example.com/mix/${Uri.encodeComponent(name)}',
            style: style,
          ),
          size: patternTile,
        ),
    ],
  ),
  gallerySection(
    'Colours and logos',
    'Brushes paint the pattern like any layer; a palette gives each '
        'ribbon or dot its own colour. Logo modules get no ribbon.',
    [
      for (final (name, code) in patternColourMixes())
        labelledCode(name, code, size: patternTile),
    ],
  ),
  gallerySection(
    'All together',
    'Halftone dots at 1/3 in a palette, round seamless outline with '
        'rings, gradient page and a logo.',
    [labelledCode('everything', allTogether(), size: patternTile)],
  ),
]);

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';
import 'package:quail_gallery/src/patterns/pattern_samples.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';
import 'package:quail_gallery/src/showcase/sections.dart';

List<Widget> _codes(List<NamedPattern> patterns) => [
  for (final (name, pattern) in patterns)
    labelledCode(
      name,
      QuailCode(
        data: 'https://example.com/pattern/${Uri.encodeComponent(name)}',
        style: QrStyle(pattern: pattern),
      ),
      size: patternTile,
    ),
];

/// Pattern styles (ADR 0029): every style, pitch, coverage and finder
/// mode, each with its scannability badge.
Widget patternsPage() => sectionedPage([
  gallerySection(
    'Styles',
    'QrPattern(style: ...) with the defaults; all inside the safe envelope.',
    _codes(patternStyles()),
  ),
  gallerySection(
    'Pitch',
    'Distance between lines in modules. Wider pitches lose reads under '
        'noise; only halftone stays inside the envelope up to 1/2.',
    _codes(patternPitches()),
  ),
  gallerySection(
    'Dark coverage',
    'Ribbon width over dark modules. Under 1 the lines leave white gaps '
        'inside dark modules. Line styles need 1.05 or more for the '
        'envelope, halftone dots 0.9.',
    _codes(patternDarks()),
  ),
  gallerySection(
    'Light coverage',
    'Hairline width over light modules; 0 leaves them empty. Above 0.12 '
        'is outside the envelope.',
    _codes(patternLights()),
  ),
  gallerySection(
    'Patterned finders',
    'The pattern also runs through the light rings of the eyes. Outside '
        'the envelope for line styles, inside for halftone up to 1/3.',
    _codes(patternFinders()),
  ),
]);

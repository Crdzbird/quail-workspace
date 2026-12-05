import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/eyes/eye_mixes.dart';
import 'package:quail_gallery/src/eyes/eye_samples.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';
import 'package:quail_gallery/src/showcase/sections.dart';

const _version7 = EncodeOptions(minVersion: 7);

List<Widget> _codes(List<NamedEyes> looks) => [
  for (final (name, frame, ball) in looks)
    labelledCode(
      name,
      QuailCode(
        data: 'https://example.com/eyes/${Uri.encodeComponent(name)}',
        encodeOptions: _version7,
        style: QrStyle(
          data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
          finderFrame: frame,
          finderBall: ball,
          alignmentFrame: frame,
          alignmentBall: ball,
        ),
      ),
      size: patternTile,
    ),
];

/// Finder eye shapes (ADR 0030): squircle frames and balls, flower and
/// petal balls, dotted frames and leaf radii, alone and combined with
/// patterns, outlines, rings and colours.
Widget eyesPage() => sectionedPage([
  gallerySection(
    'New eye shapes',
    'Version 7 codes, so the alignment patterns take the same shapes. '
        'Squircle frames and balls are inside the safe envelope; flower, '
        'petals and dotted frames stay outside (benchmarks/eyes-0030.md).',
    _codes(newEyes()),
  ),
  gallerySection(
    'Leaf radii',
    'CornerRadii.leaf rounds the two corners on the diagonal to the '
        'centre; mirroring turns every finder towards it. Up to 1.5 is '
        'inside the safe envelope.',
    _codes(leafEyes()),
  ),
  gallerySection(
    'Eyes with patterns, outlines and colours',
    'The new eyes stay solid over every pattern and fill.',
    [
      for (final (name, style, brushes) in eyeMixes())
        labelledCode(
          name,
          QuailCode(
            data: 'https://example.com/eyes/mix/${Uri.encodeComponent(name)}',
            style: style,
            brushes: brushes,
          ),
          size: patternTile,
        ),
    ],
  ),
]);

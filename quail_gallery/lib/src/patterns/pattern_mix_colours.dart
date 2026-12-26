import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';

const _logo = AssetImage('assets/logo.png');

QuailCode _code(
  String name,
  QrStyle style, {
  QuailBrushes brushes = const QuailBrushes(),
  QuailBackground background = const QuailBackground(),
  bool logo = false,
}) => QuailCode(
  data: 'https://example.com/mix/${Uri.encodeComponent(name)}',
  style: style,
  brushes: brushes,
  background: background,
  logo: logo
      ? const QuailLogo(
          image: _logo,
          spec: QrLogo.share(0.2, shape: LogoShape.circle),
        )
      : null,
);

QrStyle _pattern(QrPatternStyle s, {int palette = 0}) => QrStyle(
  pattern: QrPattern(style: s),
  finderFrame: roundedFrame,
  finderBall: circleBall,
  paletteSize: palette,
);

const _warm = PaletteBrush([
  Color(0xFFD84315),
  Color(0xFFAD1457),
  Color(0xFF6A1B9A),
  Color(0xFF1565C0),
]);

/// Patterns with gradients, palettes, colours per role, a dark page and
/// logos, ending with one code that combines them.
List<(String, QuailCode)> patternColourMixes() => [
  for (final (name, style, brush) in [
    (
      'spiral, linear gradient',
      QrPatternStyle.spiral,
      const LinearGradientBrush(colors: [Color(0xFF283593), Color(0xFFC2185B)]),
    ),
    (
      'concentric, radial gradient',
      QrPatternStyle.concentric,
      const RadialGradientBrush(colors: [Color(0xFF004D40), Color(0xFF000000)]),
    ),
    (
      'rosette, sweep gradient',
      QrPatternStyle.rosette,
      const SweepGradientBrush(
        colors: [Color(0xFF0D47A1), Color(0xFF4A148C), Color(0xFF0D47A1)],
      ),
    ),
  ])
    (
      name,
      _code(name, _pattern(style), brushes: QuailBrushes(foreground: brush)),
    ),
  (
    'mandala, eyes in their own colours',
    _code(
      'per role',
      _pattern(QrPatternStyle.mandala),
      brushes: const QuailBrushes(
        fills: {
          LayerRole.finderFrame: SolidBrush(Color(0xFFC62828)),
          LayerRole.finderBall: SolidBrush(Color(0xFF283593)),
        },
      ),
    ),
  ),
  for (final s in [QrPatternStyle.halftone, QrPatternStyle.waveLines])
    (
      '${s.name}, palette of 4',
      _code(
        'palette ${s.name}',
        _pattern(s, palette: 4),
        brushes: const QuailBrushes(foreground: _warm),
      ),
    ),
  (
    'op art, light on a dark page',
    _code(
      'dark page',
      _pattern(QrPatternStyle.opArt),
      brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
      background: const QuailBackground(brush: SolidBrush(Color(0xFF212121))),
    ),
  ),
  ('spiral, logo', _code('logo', _pattern(QrPatternStyle.spiral), logo: true)),
];

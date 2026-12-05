import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';
import 'package:quail_gallery/src/showcase/sections.dart';

const _rainbow = [
  Color(0xFFC62828),
  Color(0xFFBF360C),
  Color(0xFFAD1457),
  Color(0xFF2E7D32),
  Color(0xFF00838F),
  Color(0xFF1565C0),
  Color(0xFF4527A0),
  Color(0xFF6A1B9A),
];

QrStyle _rings(
  QrSilhouette outline, {
  int band = 4,
  double scale = 0.85,
  int palette = 0,
}) => QrStyle(
  data: ModuleStyle(shape: ModuleShape.circle, scale: scale),
  finderFrame: const EyeStyle(shape: EyeShape.rounded),
  finderBall: const EyeStyle(shape: EyeShape.circle),
  silhouette: outline,
  silhouetteFit: SilhouetteFit.seamless,
  decoration: DecorationPattern.rings,
  ringBand: band,
  paletteSize: palette,
);

Widget _code(String name, QrStyle style, [QuailBrushes? brushes]) =>
    labelledCode(
      name,
      QuailCode(
        data: 'https://example.com/decoration/${Uri.encodeComponent(name)}',
        style: style,
        brushes: brushes ?? const QuailBrushes(),
      ),
    );

/// Ring decoration (ADR 0026) by band, outline and dash width, and palette
/// colours (ADR 0025) by size, alone and with rings.
Widget decorationPage() => sectionedPage([
  gallerySection('Ring bands', 'Full rings around the code, 0 to 12.', [
    for (final band in [0, 2, 4, 8, 12])
      _code('rings, band $band', _rings(QrSilhouette.circle, band: band)),
  ]),
  gallerySection('Rings in other outlines', 'Arcs clipped to the outline.', [
    _code('squircle', _rings(QrSilhouette.squircle())),
    _code('hexagon', _rings(QrSilhouette.polygon(6))),
    _code('heart', _rings(QrSilhouette.heart)),
    _code('star', _rings(QrSilhouette.star)),
  ]),
  gallerySection('Dash width', 'Dashes follow the module scale.', [
    for (final scale in [0.5, 0.7, 0.85, 1.0])
      _code('scale $scale', _rings(QrSilhouette.circle, scale: scale)),
  ]),
  gallerySection('Palettes', 'Each module one of the palette colours.', [
    for (final size in [2, 4, 8])
      _code(
        'palette of $size',
        QrStyle(
          data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
          paletteSize: size,
        ),
        QuailBrushes(foreground: PaletteBrush(_rainbow.take(size).toList())),
      ),
    _code(
      'palette with rings',
      _rings(QrSilhouette.circle, palette: 8),
      const QuailBrushes(foreground: PaletteBrush(_rainbow)),
    ),
  ]),
]);

import 'package:quail/quail.dart';

/// Bar, chain, ring and palette styles shared with the C++ goldens
/// (ADR 0025, ADR 0026).
final Map<String, QrStyle> linkedStyles = {
  for (final (name, shape) in [
    ('bars-horizontal', ModuleShape.barsHorizontal),
    ('bars-vertical', ModuleShape.barsVertical),
    ('chain', ModuleShape.chain),
    ('chain-full', ModuleShape.chainFull),
  ])
    name: QrStyle(data: ModuleStyle(shape: shape, scale: 0.75)),
  for (final (name, outline) in [
    ('rings-circle', QrSilhouette.circle),
    ('rings-heart', QrSilhouette.heart),
  ])
    name: QrStyle(
      data: const ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.75),
      silhouette: outline,
      silhouetteFit: SilhouetteFit.seamless,
      decoration: DecorationPattern.rings,
    ),
  'palette-dots': const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.75),
    paletteSize: 4,
    paletteSeed: 3,
  ),
};

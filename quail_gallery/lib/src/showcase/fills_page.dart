import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _liquid = QrStyle(
  data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
  finderFrame: EyeStyle(shape: EyeShape.circle),
  finderBall: EyeStyle(shape: EyeShape.circle),
);

const _fills = <String, QuailBrushes>{
  'solid': QuailBrushes(foreground: SolidBrush(Color(0xFF1A237E))),
  'linear': QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF283593), Color(0xFF6A1B9A)],
    ),
  ),
  'radial': QuailBrushes(
    foreground: RadialGradientBrush(
      colors: [Color(0xFF004D40), Color(0xFF000000)],
    ),
  ),
  'sweep': QuailBrushes(
    foreground: SweepGradientBrush(
      colors: [Color(0xFF0D47A1), Color(0xFF4A148C), Color(0xFF0D47A1)],
    ),
  ),
  'per role': QuailBrushes(
    layers: {
      LayerRole.finderFrame: SolidBrush(Color(0xFFC62828)),
      LayerRole.finderBall: SolidBrush(Color(0xFF283593)),
    },
  ),
};

/// Solid, gradient and per-role fills, backgrounds and silhouettes (R4).
Widget fillsPage() {
  return codeGrid([
    for (final MapEntry(key: name, value: brushes) in _fills.entries)
      labelledCode(
        name,
        QuailCode(
          data: 'https://example.com/$name',
          style: _liquid,
          brushes: brushes,
        ),
      ),
    labelledCode(
      'circle silhouette',
      const QuailCode(
        data: 'https://example.com/circle',
        style: QrStyle(
          data: ModuleStyle(shape: ModuleShape.connected, radius: 0.5),
          silhouette: Silhouette.circle,
        ),
        background: QrBackground(
          brush: SolidBrush(Color(0xFFE8EAF6)),
          cornerRadius: 8,
        ),
      ),
    ),
  ]);
}

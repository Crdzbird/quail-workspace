import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const QuailBackground _paper = QuailBackground(
  brush: RadialGradientBrush(colors: [Color(0xFFFFFFFF), Color(0xFFE0F2F1)]),
);

Map<String, QrStyle> _outlines() => {
  'circle': const QrStyle(silhouette: QrSilhouette.circle),
  'circle, quiet zone fit': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.quietZone,
  ),
  'rounded square': QrStyle(silhouette: QrSilhouette.roundedSquare(0.6)),
  'squircle': QrStyle(silhouette: QrSilhouette.squircle()),
  'hexagon': QrStyle(silhouette: QrSilhouette.polygon(6)),
  'octagon': QrStyle(silhouette: QrSilhouette.polygon(8, rotation: 0.39)),
  'heart': QrStyle(
    silhouette: QrSilhouette.heart,
    data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  ),
  'star': QrStyle(silhouette: QrSilhouette.star),
  'shield': QrStyle(silhouette: QrSilhouette.shield),
  'speech bubble': QrStyle(silhouette: QrSilhouette.speechBubble),
  'from a Flutter path': QrStyle(
    silhouette: silhouetteFromPath(
      Path()
        ..moveTo(0, 50)
        ..quadraticBezierTo(0, 0, 50, 0)
        ..quadraticBezierTo(100, 0, 100, 50)
        ..quadraticBezierTo(100, 100, 50, 100)
        ..lineTo(0, 100)
        ..close(),
    ),
  ),
  'outer padding 3': const QrStyle(
    silhouette: QrSilhouette.circle,
    outerPadding: 3,
  ),
  'heart, seamless': QrStyle(
    silhouette: QrSilhouette.heart,
    silhouetteFit: SilhouetteFit.seamless,
    data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  ),
  'circle, seamless': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
  ),
  'star, seamless': QrStyle(
    silhouette: QrSilhouette.star,
    silhouetteFit: SilhouetteFit.seamless,
  ),
  'rabbit figure, seamless': QrStyle(
    silhouette: silhouetteFromPath(
      Path()
        ..addOval(const Rect.fromLTWH(0, 40, 80, 60))
        ..addOval(const Rect.fromLTWH(55, 25, 35, 30))
        ..addOval(const Rect.fromLTWH(58, 0, 9, 34))
        ..addOval(const Rect.fromLTWH(70, 0, 9, 34)),
    ),
    silhouetteFit: SilhouetteFit.seamless,
    data: const ModuleStyle(shape: ModuleShape.chain, scale: 0.7),
  ),
};

/// Code outlines with backgrounds of the same shape (ADR 0021), and
/// seamless ones whose modules form the shape (ADR 0024), up to any
/// figure with the code at its widest spot (ADR 0025).
Widget outlinesPage() => ColoredBox(
  color: const Color(0xFF263238),
  child: DefaultTextStyle.merge(
    style: const TextStyle(color: Color(0xFFE0E0E0)),
    child: codeGrid([
      for (final MapEntry(key: name, value: style) in _outlines().entries)
        labelledCode(
          name,
          QuailCode(
            data: 'https://example.com/outline',
            style: style,
            background: _paper,
          ),
        ),
    ]),
  ),
);

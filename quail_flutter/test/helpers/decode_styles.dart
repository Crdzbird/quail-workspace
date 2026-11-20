import 'package:quail_flutter/quail_flutter.dart';

/// Styles that `render_decode_test.dart` paints and reads back.
final Map<String, QrStyle> decodeStyles = {
  'default': const QrStyle(),
  'liquid circle eyes': const QrStyle(
    data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
  ),
  'dots leaf eyes': const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(topLeft: 2, bottomRight: 2),
    ),
  ),
  'circle silhouette': const QrStyle(
    data: ModuleStyle(shape: ModuleShape.connected, radius: 0.5),
    silhouette: QrSilhouette.circle,
  ),
  'circle around the quiet zone': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.quietZone,
  ),
  'rounded square': QrStyle(silhouette: QrSilhouette.roundedSquare(0.5)),
  'squircle': QrStyle(silhouette: QrSilhouette.squircle()),
  'hexagon': QrStyle(silhouette: QrSilhouette.polygon(6)),
  'heart': QrStyle(silhouette: QrSilhouette.heart),
  'star': QrStyle(silhouette: QrSilhouette.star),
  'shield': QrStyle(silhouette: QrSilhouette.shield),
  'speech bubble': QrStyle(silhouette: QrSilhouette.speechBubble),
  'outer padding': const QrStyle(outerPadding: 3),
  'seamless heart': QrStyle(
    silhouette: QrSilhouette.heart,
    silhouetteFit: SilhouetteFit.seamless,
    data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  ),
  'seamless circle': const QrStyle(
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
  ),
  'seamless star': QrStyle(
    silhouette: QrSilhouette.star,
    silhouetteFit: SilhouetteFit.seamless,
  ),
};

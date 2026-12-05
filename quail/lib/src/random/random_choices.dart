import 'package:quail/src/api/decoration_pattern.dart';
import 'package:quail/src/api/logo_shape.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/api/qr_silhouette.dart';
import 'package:quail/src/api/silhouette_fit.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';

bool _safe(QrRandomOptions o) => o.safety == QrRandomSafety.scannable;

/// Module shapes to pick from.
List<ModuleShape> moduleChoices(QrRandomOptions o) =>
    o.moduleShapes ?? ModuleShape.values;

/// Scale range of [shape]: the caller's, or the widest the safe envelope
/// takes for that shape (ADR 0022, 0025).
({double min, double max}) scaleRange(ModuleShape shape, QrRandomOptions o) =>
    o.scale ??
    (!_safe(o)
        ? (min: 0.4, max: 1.0)
        : switch (shape) {
            ModuleShape.barsHorizontal ||
            ModuleShape.barsVertical => (min: 0.5, max: 1.0),
            ModuleShape.chain || ModuleShape.chainFull => (min: 0.6, max: 0.8),
            ModuleShape.connected || ModuleShape.liquid => (min: 1.0, max: 1.0),
            _ => (min: 0.8, max: 1.0),
          });

final List<QrSilhouette> _outlines = [
  QrSilhouette.square,
  QrSilhouette.circle,
  QrSilhouette.roundedSquare(0.5),
  QrSilhouette.squircle(),
  QrSilhouette.squircle(6),
  QrSilhouette.polygon(6),
  QrSilhouette.polygon(8, rotation: 0.39),
  QrSilhouette.heart,
  QrSilhouette.star,
  QrSilhouette.shield,
  QrSilhouette.speechBubble,
];

/// Outlines: every built-in and preset one.
List<QrSilhouette> outlineChoices(QrRandomOptions o) => o.outlines ?? _outlines;

/// Fits: symbol or seamless inside the envelope, all three otherwise.
List<SilhouetteFit> fitChoices(QrRandomOptions o) =>
    o.fits ??
    (_safe(o)
        ? const [SilhouetteFit.symbol, SilhouetteFit.seamless]
        : SilhouetteFit.values);

/// Decoration patterns.
List<DecorationPattern> decorationChoices(QrRandomOptions o) =>
    o.decorations ?? DecorationPattern.values;

/// Logo shapes.
List<LogoShape> logoChoices(QrRandomOptions o) =>
    o.logoShapes ?? LogoShape.values;

/// Logo share range: 15 to 25 percent inside the envelope.
({double min, double max}) logoShareRange(QrRandomOptions o) =>
    o.logoShare ?? (_safe(o) ? (min: 0.15, max: 0.25) : (min: 0.1, max: 0.3));

/// Outer padding of a look with [outline]: the caller's, or 2 modules
/// around any outline but the square, so nothing drawn reaches the edge of
/// the canvas (ADR 0028). Throws an [ArgumentError] outside 0 to 16.
int paddingOf(QrSilhouette outline, QrRandomOptions o) {
  final padding = o.outerPadding ?? (outline == QrSilhouette.square ? 0 : 2);
  if (padding < 0 || padding > 16) {
    throw ArgumentError.value(padding, 'outerPadding', 'must be 0 to 16');
  }
  return padding;
}

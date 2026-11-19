import 'dart:ui';

import 'package:quail_flutter/src/motion/fade_paint.dart';

/// Cross-fades one layer between two scenes (ADR 0016): the old path in
/// the old brush and the new path in the new brush are summed in a layer,
/// which keeps the coverage exact.
final class LayerFade {
  /// Creates a fade from [from] (null to reveal) to [to]. With [same] the
  /// paths and brushes are equal and the layer is drawn once.
  factory({
    required Path? from,
    required Path? to,
    required FadePaint? fromPaint,
    required FadePaint toPaint,
    required bool same,
  }) = LayerFade._;

  new _({
    required this.from,
    required this.to,
    required this.fromPaint,
    required this.toPaint,
    required this.same,
  });

  /// The old path, in the old scene's units.
  final Path? from;

  /// The new path, in the new scene's units.
  final Path? to;

  /// The old brush.
  final FadePaint? fromPaint;

  /// The new brush, summed with `BlendMode.plus`.
  final FadePaint toPaint;

  /// Whether the paths and brushes are equal.
  final bool same;

  /// Paints the layer at progress [t] into [area], scaling the old scene
  /// by [fromScale] and the new one by [toScale].
  void paint(
    Canvas canvas,
    Rect area,
    Offset fromScale,
    Offset toScale,
    double t,
  ) {
    final old = from;
    final next = to;
    final oldPaint = fromPaint;
    if (same && next != null && oldPaint != null) {
      canvas
        ..save()
        ..scale(toScale.dx, toScale.dy)
        ..drawPath(next, oldPaint.at(1))
        ..restore();
      return;
    }
    canvas.saveLayer(area, Paint());
    if (old != null && oldPaint != null) {
      canvas
        ..save()
        ..scale(fromScale.dx, fromScale.dy)
        ..drawPath(old, oldPaint.at(1 - t))
        ..restore();
    }
    if (next != null) {
      canvas
        ..scale(toScale.dx, toScale.dy)
        ..drawPath(next, toPaint.at(t));
    }
    canvas.restore();
  }
}

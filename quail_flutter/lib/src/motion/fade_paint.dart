import 'dart:ui';

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A brush's paint whose opacity can change per frame without rebuilding
/// its shader.
final class FadePaint {
  /// Creates the paint of [brush] for [bounds], drawn with [blendMode].
  factory(QrBrush brush, Rect bounds, {BlendMode blendMode = .srcOver}) {
    final paint = brush.toPaint(bounds)..blendMode = blendMode;
    return FadePaint._(paint, paint.color);
  }

  new _(this.paint, this.base);

  /// The paint.
  final Paint paint;

  /// The paint's colour at full opacity.
  final Color base;

  /// Sets the opacity to [alpha] times the base opacity and returns the
  /// paint.
  Paint at(double alpha) {
    paint.color = base.withValues(alpha: base.a * alpha.clamp(0, 1));
    return paint;
  }
}

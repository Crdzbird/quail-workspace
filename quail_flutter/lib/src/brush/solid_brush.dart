import 'dart:ui';

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A single colour.
final class SolidBrush implements QrBrush {
  /// Creates a brush of [color].
  const factory(Color color) = SolidBrush._;

  const new _(this.color);

  /// The colour.
  final Color color;

  @override
  Paint toPaint(Rect bounds) => Paint()..color = color;

  @override
  List<Color> get colors => [color];
}

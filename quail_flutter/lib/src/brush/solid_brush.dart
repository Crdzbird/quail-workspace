import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// A single colour.
@immutable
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

  @override
  bool operator ==(Object other) => other is SolidBrush && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

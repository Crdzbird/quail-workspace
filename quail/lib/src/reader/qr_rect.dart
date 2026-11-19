import 'package:meta/meta.dart';

/// A rectangle in whole pixels.
@immutable
final class QrRect {
  /// Creates a rectangle.
  const factory(int left, int top, int width, int height) = QrRect._;

  const new _(this.left, this.top, this.width, this.height);

  /// Left edge.
  final int left;

  /// Top edge.
  final int top;

  /// Width.
  final int width;

  /// Height.
  final int height;

  /// Whether the point ([x], [y]) lies inside.
  bool contains(num x, num y) =>
      x >= left && y >= top && x < left + width && y < top + height;

  @override
  bool operator ==(Object other) =>
      other is QrRect &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'QrRect($left, $top, $width, $height)';
}

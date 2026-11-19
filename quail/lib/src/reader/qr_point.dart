import 'package:meta/meta.dart';

/// A point in source pixels.
@immutable
final class QrPoint {
  /// Creates a point.
  const factory(int x, int y) = QrPoint._;

  const new _(this.x, this.y);

  /// Horizontal position.
  final int x;

  /// Vertical position.
  final int y;

  @override
  bool operator ==(Object other) =>
      other is QrPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'QrPoint($x, $y)';
}

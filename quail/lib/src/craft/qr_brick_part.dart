import 'package:meta/meta.dart';

/// One plate of a brick plan (ADR 0080): where it sits on the baseplate,
/// in studs from the top left, how many studs it covers across and down,
/// and its colour.
@immutable
final class QrBrickPart {
  /// Creates a part.
  const factory({
    required int x,
    required int y,
    required int width,
    required int height,
    required bool dark,
  }) = QrBrickPart._;

  const new _({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.dark,
  });

  /// The column of its top left stud.
  final int x;

  /// The row of its top left stud.
  final int y;

  /// Studs across.
  final int width;

  /// Studs down.
  final int height;

  /// Whether the plate is dark (black) rather than light (white).
  final bool dark;

  /// The plate's size as `short x long`, such as `2x4`.
  String get size => width < height ? '${width}x$height' : '${height}x$width';

  /// Whether the part covers the stud at column [sx], row [sy].
  bool covers(int sx, int sy) =>
      sx >= x && sy >= y && sx < x + width && sy < y + height;
}

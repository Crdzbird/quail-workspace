import 'dart:ui';

/// Paints one layer of a code. Extend it for custom fills, and give a
/// custom brush `==` and `hashCode`: motion compares brushes to decide
/// whether colours changed, and a brush that is never equal cross-fades on
/// every rebuild.
abstract class QrBrush {
  /// A paint for a layer drawn inside [bounds], in the code's units.
  Paint toPaint(Rect bounds);

  /// Colours this brush can produce, for the contrast guard. Empty when
  /// unknown, as for images and shaders.
  List<Color> get colors;
}

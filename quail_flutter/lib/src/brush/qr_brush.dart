import 'dart:ui';

/// Paints one layer of a code. Implement it for custom fills.
abstract interface class QrBrush {
  /// A paint for a layer drawn inside [bounds], in the code's units.
  Paint toPaint(Rect bounds);

  /// Colours this brush can produce, for the contrast guard. Empty when
  /// unknown, as for images and shaders.
  List<Color> get colors;
}

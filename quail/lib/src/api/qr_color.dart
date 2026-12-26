import 'package:quail/src/api/keyed_value.dart';

/// An sRGB colour packed as 0xAARRGGBB.
final class QrColor with KeyedValue {
  /// Creates a colour from a packed 0xAARRGGBB value.
  const factory(int argb) = QrColor._;

  const new _(this.argb);

  /// Opaque black.
  static const QrColor black = QrColor._(0xFF000000);

  /// Opaque white.
  static const QrColor white = QrColor._(0xFFFFFFFF);

  /// Fully transparent.
  static const QrColor transparent = QrColor._(0x00000000);

  /// The packed value.
  final int argb;

  /// Alpha, 0 to 255.
  int get a => argb >> 24 & 0xFF;

  /// Red, 0 to 255.
  int get r => argb >> 16 & 0xFF;

  /// Green, 0 to 255.
  int get g => argb >> 8 & 0xFF;

  /// Blue, 0 to 255.
  int get b => argb & 0xFF;

  @override
  Object get valueKey => argb;
}

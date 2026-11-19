import 'dart:ffi';

/// Mirror of the C `qr_logo_options` struct.
final class LogoOptionsStruct extends Struct {
  /// Size of the struct in bytes.
  @Uint32()
  external int structSize;

  /// Centre x in units.
  @Int32()
  external int centerX;

  /// Centre y in units.
  @Int32()
  external int centerY;

  /// Width in units.
  @Int32()
  external int width;

  /// Height in units.
  @Int32()
  external int height;

  /// 0 rectangle, 1 rounded rectangle, 2 circle.
  @Int32()
  external int shape;

  /// Corner radius in units.
  @Int32()
  external int cornerRadius;

  /// Padding ring in units.
  @Int32()
  external int padding;

  /// Budget numerator.
  @Int32()
  external int budgetNumerator;

  /// Budget denominator.
  @Int32()
  external int budgetDenominator;

  /// 1 to keep alignment patterns under the logo.
  @Int32()
  external int keepAlignment;
}

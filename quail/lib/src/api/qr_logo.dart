import 'package:quail/src/api/logo_shape.dart';

/// A logo placed on a code; sizes in modules (ADR 0015).
final class QrLogo {
  /// Creates a logo. A null centre means the centre of the symbol.
  /// [budget] is the share of each block's correction capacity the logo may
  /// use, 0 to 1 (default one half).
  const factory({
    required double width,
    required double height,
    LogoShape shape,
    double cornerRadius,
    double padding,
    double? centerX,
    double? centerY,
    double budget,
    bool keepAlignment,
  }) = QrLogo._;

  const new _({
    required this.width,
    required this.height,
    this.shape = LogoShape.rect,
    this.cornerRadius = 0,
    this.padding = 0.5,
    this.centerX,
    this.centerY,
    this.budget = 0.5,
    this.keepAlignment = true,
  });

  /// Logo width in modules.
  final double width;

  /// Logo height in modules.
  final double height;

  /// Outline of the logo and its excavation.
  final LogoShape shape;

  /// Corner radius in modules for [LogoShape.roundedRect].
  final double cornerRadius;

  /// Light ring around the logo, in modules.
  final double padding;

  /// Centre x in modules from the symbol's left edge, or null for centred.
  final double? centerX;

  /// Centre y in modules from the symbol's top edge, or null for centred.
  final double? centerY;

  /// Share of each block's correction capacity the logo may use.
  final double budget;

  /// Keep alignment patterns visible under the logo.
  final bool keepAlignment;

  /// A copy with another size.
  QrLogo resized(double width, double height) => QrLogo(
    width: width,
    height: height,
    shape: shape,
    cornerRadius: cornerRadius * width / this.width,
    padding: padding,
    centerX: centerX,
    centerY: centerY,
    budget: budget,
    keepAlignment: keepAlignment,
  );
}

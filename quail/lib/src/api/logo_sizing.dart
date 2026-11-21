import 'package:quail/src/api/qr_logo.dart';

/// Sizing of a [QrLogo] in modules (ADR 0015).
extension LogoSizing on QrLogo {
  /// This logo in modules on a symbol of [size] modules.
  QrLogo forSymbol(int size) => switch (share) {
    null => this,
    final s when s > 0 && s <= 1 => resized(s * size, s * size * height),
    final s => throw ArgumentError.value(s, 'share', 'must be in (0, 1]'),
  };

  /// A copy with another size, in modules.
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

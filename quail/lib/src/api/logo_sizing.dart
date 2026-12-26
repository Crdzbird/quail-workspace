import 'package:quail/src/api/logo_artwork.dart';
import 'package:quail/src/api/qr_logo.dart';

/// Sizing of a [QrLogo] in modules (ADR 0015, 0031).
extension LogoSizing on QrLogo {
  /// This logo in modules on a symbol of [size] modules. A share logo is
  /// snapped so that its padded box ends on module edges: the light ring
  /// around it is as wide on every side.
  QrLogo forSymbol(int size) => switch (share) {
    null => this,
    final s when s > 0 && s <= 1 => resized(
      _snap(s * size, size),
      _snap(s * size * height, size),
    ),
    final s => throw ArgumentError.value(s, 'share', 'must be in (0, 1]'),
  };

  double _snap(double side, int size) {
    final padded = side + 2 * padding;
    final whole = size - 2 * ((size - padded) / 2).round();
    final snapped = whole - 2 * padding;
    return snapped > 0 ? snapped : side;
  }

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
    artwork: artwork,
  );

  /// A copy whose excavation follows [cells] (ADR 0031), or the whole shape
  /// when null.
  QrLogo withArtwork(LogoArtwork? cells) => share == null
      ? QrLogo(
          width: width,
          height: height,
          shape: shape,
          cornerRadius: cornerRadius,
          padding: padding,
          centerX: centerX,
          centerY: centerY,
          budget: budget,
          keepAlignment: keepAlignment,
          artwork: cells,
        )
      : QrLogo.share(
          share!,
          aspect: height,
          shape: shape,
          cornerRadius: cornerRadius,
          padding: padding,
          budget: budget,
          keepAlignment: keepAlignment,
          artwork: cells,
        );
}

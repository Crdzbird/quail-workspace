import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/api/logo_artwork.dart';
import 'package:quail/src/api/logo_shape.dart';
import 'package:quail/src/api/qr_logo_key.dart';

/// A logo placed on a code; sizes in modules (ADR 0015).
final class QrLogo with KeyedValue, QrLogoValue {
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
    LogoArtwork? artwork,
  }) = QrLogo._;

  /// A centred logo [share] of the symbol's width wide (above 0, at most
  /// 1) and [aspect] times as tall. [cornerRadius] is a share of the logo's
  /// width. The widget picks the smallest version where it fits.
  const factory share(
    double share, {
    double aspect,
    LogoShape shape,
    double cornerRadius,
    double padding,
    double budget,
    bool keepAlignment,
    LogoArtwork? artwork,
  }) = QrLogo._share;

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
    this.artwork,
  }) : share = null;

  const new _share(
    double this.share, {
    double aspect = 1,
    this.shape = LogoShape.rect,
    this.cornerRadius = 0,
    this.padding = 0.5,
    this.budget = 0.5,
    this.keepAlignment = true,
    this.artwork,
  }) : width = 1,
       height = aspect,
       centerX = null,
       centerY = null;

  /// Share of the symbol's width, or null when sized in modules.
  final double? share;

  /// Logo width in modules; 1 for a [share] logo, whose size in modules
  /// comes from `forSymbol`.
  final double width;

  /// Logo height in modules; for a [share] logo, the height as a share of
  /// the width.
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

  /// Where the artwork shows inside the shape (ADR 0031), or null to
  /// excavate the whole shape. `QuailLogo` measures it from the image.
  final LogoArtwork? artwork;
}

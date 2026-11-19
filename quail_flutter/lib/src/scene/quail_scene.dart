import 'dart:ui';

import 'package:quail/quail.dart';

/// Everything needed to paint a code, built once and cached.
///
/// Coordinates are in units of 1/1024 module; painting only scales the
/// canvas and fills these paths, so no native call happens per frame.
final class QuailScene {
  /// Creates a scene.
  const factory({
    required QrCode code,
    required double width,
    required double height,
    required List<(LayerRole, Path)> layers,
    Rect? logoRect,
    Path? logoClip,
    LogoVerdict? logoVerdict,
  }) = QuailScene._;

  const new _({
    required this.code,
    required this.width,
    required this.height,
    required this.layers,
    this.logoRect,
    this.logoClip,
    this.logoVerdict,
  });

  /// The encoded code (after any error correction raise for a logo).
  final QrCode code;

  /// Width in units.
  final double width;

  /// Height in units.
  final double height;

  /// Filled layers in paint order.
  final List<(LayerRole, Path)> layers;

  /// Where the logo image goes, or null without a logo.
  final Rect? logoRect;

  /// The logo's outline minus kept alignment patterns.
  final Path? logoClip;

  /// The solver's verdict for the requested logo, or null without a logo.
  final LogoVerdict? logoVerdict;

  /// The bounds of the whole code.
  Rect get bounds => Rect.fromLTWH(0, 0, width, height);
}

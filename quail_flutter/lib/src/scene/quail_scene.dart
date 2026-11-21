import 'dart:typed_data';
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
    List<List<Path>> slots,
    Path? outline,
    QrStyle style,
    Offset gridOrigin,
    Uint8List? hidden,
    Rect? logoRect,
    Path? logoClip,
    LogoVerdict? logoVerdict,
  }) = QuailScene._;

  const new _({
    required this.code,
    required this.width,
    required this.height,
    required this.layers,
    this.slots = const [],
    this.outline,
    this.style = const QrStyle(),
    this.gridOrigin = Offset.zero,
    this.hidden,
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

  /// Per layer, its subpaths by palette slot (ADR 0025); an empty list for
  /// a layer without slots, and no entries at all without a palette.
  final List<List<Path>> slots;

  /// The silhouette outline, for a background of the same shape; null for
  /// a square code without outer padding (ADR 0021).
  final Path? outline;

  /// The style the geometry was built with.
  final QrStyle style;

  /// Offset of the symbol's first module from the top left, in units; the
  /// symbol may sit off centre in a figure (ADR 0025).
  final Offset gridOrigin;

  /// Modules the logo excavated (one byte per module), or null.
  final Uint8List? hidden;

  /// Where the logo image goes, or null without a logo.
  final Rect? logoRect;

  /// The logo's outline minus kept alignment patterns.
  final Path? logoClip;

  /// The solver's verdict for the requested logo, or null without a logo.
  final LogoVerdict? logoVerdict;

  /// The bounds of the whole code.
  Rect get bounds => Rect.fromLTWH(0, 0, width, height);

  /// The path of [role], or null when the scene has no such layer.
  Path? layer(LayerRole role) {
    for (final (r, path) in layers) {
      if (r == role) {
        return path;
      }
    }
    return null;
  }
}

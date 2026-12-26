import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';

/// What sits behind the code (R4).
@immutable
final class QuailBackground {
  /// Creates a background. [cornerRadius] is in modules.
  const factory({
    QrBrush brush,
    ImageProvider? image,
    BoxFit fit,
    double opacity,
    BlendMode blendMode,
    double cornerRadius,
    QrBackgroundShape shape,
  }) = QuailBackground._;

  const new _({
    this.brush = const SolidBrush(Color(0xFFFFFFFF)),
    this.image,
    this.fit = BoxFit.cover,
    this.opacity = 1,
    this.blendMode = BlendMode.srcOver,
    this.cornerRadius = 0,
    this.shape = QrBackgroundShape.outline,
  });

  /// Fill under everything (and under the image).
  final QrBrush brush;

  /// Optional image over the fill.
  final ImageProvider? image;

  /// How the image fits the code.
  final BoxFit fit;

  /// Image opacity, 0 to 1.
  final double opacity;

  /// Blend mode of the image.
  final BlendMode blendMode;

  /// Corner radius of the background in modules.
  final double cornerRadius;

  /// Whether the background follows the code's outline (ADR 0021) or fills
  /// the rectangle with [cornerRadius].
  final QrBackgroundShape shape;

  @override
  bool operator ==(Object other) =>
      other is QuailBackground &&
      other.brush == brush &&
      other.image == image &&
      other.fit == fit &&
      other.opacity == opacity &&
      other.blendMode == blendMode &&
      other.cornerRadius == cornerRadius &&
      other.shape == shape;

  @override
  int get hashCode =>
      Object.hash(brush, image, fit, opacity, blendMode, cornerRadius, shape);
}

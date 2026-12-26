import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// A look made from a logo by `brandFromLogo` (ADR 0052): the logo's
/// colours as a gradient with safe contrast, shapes that echo its outline,
/// a ground tinted with its main colour, and the logo itself.
@immutable
final class QuailBrand {
  /// Creates a brand.
  const factory({
    required List<Color> palette,
    required String shapes,
    required QrStyle style,
    required QuailBrushes brushes,
    required QuailBackground background,
    required QuailLogo logo,
  }) = QuailBrand._;

  const new _({
    required this.palette,
    required this.shapes,
    required this.style,
    required this.brushes,
    required this.background,
    required this.logo,
  });

  /// The logo's main colours, strongest first.
  final List<Color> palette;

  /// The preset shapes chosen, such as `rounded`.
  final String shapes;

  /// The style.
  final QrStyle style;

  /// The brushes.
  final QuailBrushes brushes;

  /// The ground.
  final QuailBackground background;

  /// The logo.
  final QuailLogo logo;

  /// A code of [data] in this brand.
  QuailCode code(String data) => QuailCode(
    data: data,
    style: style,
    brushes: brushes,
    background: background,
    logo: logo,
  );
}

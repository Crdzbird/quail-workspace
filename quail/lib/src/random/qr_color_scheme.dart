import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/random/qr_fill_mode.dart';

/// The colours of a random look (ADR 0027), as plain data that painters
/// and exports map to their own fills.
final class QrColorScheme {
  /// Creates a scheme.
  const factory({
    required QrColor background,
    required QrFillMode mode,
    required List<QrColor> fills,
    required QrColor eyes,
    double angle,
  }) = QrColorScheme._;

  const new _({
    required this.background,
    required this.mode,
    required this.fills,
    required this.eyes,
    this.angle = 0,
  });

  /// Behind the code.
  final QrColor background;

  /// How [fills] colour the modules.
  final QrFillMode mode;

  /// One colour for solid, two or three for a gradient, the palette for
  /// palette.
  final List<QrColor> fills;

  /// Finder and alignment patterns.
  final QrColor eyes;

  /// Direction of a gradient in degrees, 0 left to right, 90 top to
  /// bottom.
  final double angle;

  /// Whether the background is darker than the modules.
  bool get inverted => fills.isNotEmpty && _dark(background) > _dark(fills[0]);

  static int _dark(QrColor c) => 765 - c.r - c.g - c.b;
}

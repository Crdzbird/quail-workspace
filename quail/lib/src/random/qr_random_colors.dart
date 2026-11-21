import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/random/qr_fill_mode.dart';

/// Limits on the colours of random looks (ADR 0027); null means any.
final class QrRandomColors {
  /// Creates colour limits.
  const factory({
    List<QrFillMode>? modes,
    ({int from, int to})? hues,
    List<QrColor>? fills,
    QrColor? background,
    bool? darkBackground,
  }) = QrRandomColors._;

  const new _({
    this.modes,
    this.hues,
    this.fills,
    this.background,
    this.darkBackground,
  });

  /// Fill modes to pick from.
  final List<QrFillMode>? modes;

  /// Hue range in degrees for generated colours; `from` may exceed `to`
  /// to wrap through red.
  final ({int from, int to})? hues;

  /// Fill colours to pick from instead of generated ones.
  final List<QrColor>? fills;

  /// A fixed background colour.
  final QrColor? background;

  /// Light modules on a dark background; the scannable mode never picks
  /// it unless set here.
  final bool? darkBackground;
}

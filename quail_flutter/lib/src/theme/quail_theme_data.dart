import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/contrast/fix_contrast.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// The colours codes take in an app (ADR 0040): brushes and a background
/// with a contrast of at least 4.5, dark modules on a light ground even in
/// dark themes, because most scanners read that best.
@immutable
final class QuailThemeData {
  /// Creates a theme from its parts.
  const factory({
    required QuailBrushes brushes,
    required QuailBackground background,
  }) = QuailThemeData._;

  const new _({required this.brushes, required this.background});

  /// A theme from an app's [primary] colour and its [surface]: on a light
  /// surface the code sits on it in the primary colour; on a dark surface
  /// it sits on a light plate tinted with the primary colour, rounded by
  /// [plateRadius] modules.
  factory fromColors({
    required Color primary,
    required Color surface,
    double plateRadius = 2,
  }) {
    final dark = surface.computeLuminance() < 0.3;
    final ground = dark
        ? Color.lerp(const Color(0xFFFFFFFF), primary, 0.08)!
        : surface;
    return QuailThemeData(
      brushes: QuailBrushes(
        foreground: SolidBrush(fixContrast(primary, ground)),
      ),
      background: QuailBackground(
        brush: SolidBrush(ground),
        cornerRadius: dark ? plateRadius : 0,
      ),
    );
  }

  /// Brushes of codes that set none.
  final QuailBrushes brushes;

  /// Background of codes that set none.
  final QuailBackground background;

  @override
  bool operator ==(Object other) =>
      other is QuailThemeData &&
      other.brushes == brushes &&
      other.background == background;

  @override
  int get hashCode => Object.hash(brushes, background);
}

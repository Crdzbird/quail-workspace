import 'package:quail/src/api/decoration_pattern.dart';
import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/logo_shape.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/api/qr_pattern_style.dart';
import 'package:quail/src/api/qr_silhouette.dart';
import 'package:quail/src/api/silhouette_fit.dart';
import 'package:quail/src/random/qr_random_colors.dart';
import 'package:quail/src/random/qr_random_safety.dart';

/// What a random look may pick (ADR 0027). Null means every choice the
/// [safety] mode allows; a one-element list pins that part.
final class QrRandomOptions {
  /// Creates options.
  const factory({
    QrRandomSafety safety,
    List<ModuleShape>? moduleShapes,
    ({double min, double max})? scale,
    List<EyeShape>? eyeFrames,
    List<EyeShape>? eyeBalls,
    List<QrSilhouette>? outlines,
    List<SilhouetteFit>? fits,
    List<DecorationPattern>? decorations,
    QrRandomColors colors,
    List<LogoShape>? logoShapes,
    ({double min, double max})? logoShare,
    int? outerPadding,
    List<QrPatternStyle>? patterns,
  }) = QrRandomOptions._;

  const new _({
    this.safety = QrRandomSafety.scannable,
    this.moduleShapes,
    this.scale,
    this.eyeFrames,
    this.eyeBalls,
    this.outlines,
    this.fits,
    this.decorations,
    this.colors = const QrRandomColors(),
    this.logoShapes,
    this.logoShare,
    this.outerPadding,
    this.patterns,
  });

  /// Scannable (default) or anything.
  final QrRandomSafety safety;

  /// Module shapes.
  final List<ModuleShape>? moduleShapes;

  /// Module scale range, 0 to 1; null picks a range per shape.
  final ({double min, double max})? scale;

  /// Finder frame shapes.
  final List<EyeShape>? eyeFrames;

  /// Finder ball shapes.
  final List<EyeShape>? eyeBalls;

  /// Outlines.
  final List<QrSilhouette>? outlines;

  /// Outline fits.
  final List<SilhouetteFit>? fits;

  /// Decoration patterns around the code.
  final List<DecorationPattern>? decorations;

  /// Colour limits.
  final QrRandomColors colors;

  /// Logo shapes, when a logo is asked for.
  final List<LogoShape>? logoShapes;

  /// Logo width as a share of the code's, when a logo is asked for.
  final ({double min, double max})? logoShare;

  /// Empty modules between the outline and the edge of the canvas, 0 to
  /// 16; null gives 2 to every look with an outline and 0 to a square one,
  /// whose quiet zone is already inside its canvas (ADR 0028). Looks
  /// throw an [ArgumentError] when it is outside 0 to 16.
  final int? outerPadding;

  /// Pattern styles over the modules (ADR 0029): null gives half the looks
  /// one of every style, an empty list none, a list always one of it.
  final List<QrPatternStyle>? patterns;
}

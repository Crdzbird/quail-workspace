import 'package:quail/src/api/decoration_pattern.dart';
import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_silhouette.dart';
import 'package:quail/src/api/silhouette_fit.dart';

/// Everything that shapes the geometry of a code (R3).
final class QrStyle {
  /// Creates a style. [quietZone] is in modules, 0 to 64; values under 4
  /// are outside ISO/IEC 18004 and may not scan everywhere.
  const factory({
    int quietZone,
    ModuleStyle data,
    bool timingAsData,
    ModuleStyle timing,
    EyeStyle finderFrame,
    EyeStyle finderBall,
    EyeStyle alignmentFrame,
    EyeStyle alignmentBall,
    QrSilhouette silhouette,
    SilhouetteFit silhouetteFit,
    int outerPadding,
    int decorationSeed,
    DecorationPattern decoration,
    int ringBand,
    int paletteSize,
    int paletteSeed,
  }) = QrStyle._;

  const new _({
    this.quietZone = 4,
    this.data = const ModuleStyle(),
    this.timingAsData = true,
    this.timing = const ModuleStyle(),
    this.finderFrame = const EyeStyle(),
    this.finderBall = const EyeStyle(),
    this.alignmentFrame = const EyeStyle(),
    this.alignmentBall = const EyeStyle(),
    this.silhouette = QrSilhouette.square,
    this.silhouetteFit = SilhouetteFit.symbol,
    this.outerPadding = 0,
    this.decorationSeed = 0,
    this.decoration = DecorationPattern.modules,
    this.ringBand = 4,
    this.paletteSize = 0,
    this.paletteSeed = 0,
  });

  /// Quiet zone in modules.
  final int quietZone;

  /// Style of data, format, version and decoration modules.
  final ModuleStyle data;

  /// Whether timing modules use [data] and its layer.
  final bool timingAsData;

  /// Style of timing modules when [timingAsData] is false.
  final ModuleStyle timing;

  /// Finder frame style.
  final EyeStyle finderFrame;

  /// Finder ball style.
  final EyeStyle finderBall;

  /// Alignment frame style.
  final EyeStyle alignmentFrame;

  /// Alignment ball style.
  final EyeStyle alignmentBall;

  /// Outer outline (ADR 0021).
  final QrSilhouette silhouette;

  /// What the outline must contain; [SilhouetteFit.symbol] keeps it close
  /// to the code.
  final SilhouetteFit silhouetteFit;

  /// Empty modules between the outline and the edge, 0 to 16.
  final int outerPadding;

  /// Seed mixed into the decoration pattern.
  final int decorationSeed;

  /// What fills the outline around the code (ADR 0026).
  final DecorationPattern decoration;

  /// With [DecorationPattern.rings], full rings around the code, 0 to 32;
  /// the outline grows to hold them.
  final int ringBand;

  /// Palette slots for data and decoration modules, 0 (off) to 16
  /// (ADR 0025); paint them with a palette brush or export palette.
  final int paletteSize;

  /// Seed of each module's slot.
  final int paletteSeed;
}

import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/silhouette.dart';

/// Everything that shapes the geometry of a code (R3).
final class QrStyle {
  /// Creates a style. [quietZone] is in modules, 0 to 64.
  const factory({
    int quietZone,
    ModuleStyle data,
    bool timingAsData,
    ModuleStyle timing,
    EyeStyle finderFrame,
    EyeStyle finderBall,
    EyeStyle alignmentFrame,
    EyeStyle alignmentBall,
    Silhouette silhouette,
    int decorationSeed,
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
    this.silhouette = Silhouette.square,
    this.decorationSeed = 0,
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

  /// Outer outline.
  final Silhouette silhouette;

  /// Seed mixed into the decoration pattern.
  final int decorationSeed;
}

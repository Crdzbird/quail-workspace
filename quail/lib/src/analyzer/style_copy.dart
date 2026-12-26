import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_types.dart';

/// A copy of [s] with the given parts replaced; [noPattern] drops its
/// pattern.
QrStyle restyle(
  QrStyle s, {
  int? quietZone,
  ModuleStyle? data,
  ModuleStyle? timing,
  EyeStyle? finderFrame,
  EyeStyle? finderBall,
  EyeStyle? alignmentFrame,
  EyeStyle? alignmentBall,
  QrPattern? pattern,
  bool noPattern = false,
}) => QrStyle(
  quietZone: quietZone ?? s.quietZone,
  data: data ?? s.data,
  timingAsData: s.timingAsData,
  timing: timing ?? s.timing,
  finderFrame: finderFrame ?? s.finderFrame,
  finderBall: finderBall ?? s.finderBall,
  alignmentFrame: alignmentFrame ?? s.alignmentFrame,
  alignmentBall: alignmentBall ?? s.alignmentBall,
  silhouette: s.silhouette,
  silhouetteFit: s.silhouetteFit,
  outerPadding: s.outerPadding,
  decorationSeed: s.decorationSeed,
  decoration: s.decoration,
  ringBand: s.ringBand,
  paletteSize: s.paletteSize,
  paletteSeed: s.paletteSeed,
  pattern: noPattern ? null : pattern ?? s.pattern,
);

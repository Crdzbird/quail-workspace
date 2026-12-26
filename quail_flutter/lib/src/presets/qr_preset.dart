import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// A tested look: a style inside the safe envelope with colours of at
/// least 4.5:1 contrast (ADR 0042).
@immutable
final class QrPreset {
  /// Creates a preset.
  const factory({
    required String name,
    required QrStyle style,
    required QuailBrushes brushes,
    required QuailBackground background,
  }) = QrPreset._;

  const new _({
    required this.name,
    required this.style,
    required this.brushes,
    required this.background,
  });

  /// Style and palette, such as `dots sunset`.
  final String name;

  /// The shapes.
  final QrStyle style;

  /// The colours of the modules.
  final QuailBrushes brushes;

  /// What the code sits on.
  final QuailBackground background;

  /// A code of [data] in this look.
  QuailCode code(String data, {QuailLogo? logo}) => QuailCode(
    data: data,
    style: style,
    brushes: brushes,
    background: background,
    logo: logo,
  );
}

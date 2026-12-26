import 'package:flutter/foundation.dart';
import 'package:quail_flutter/src/presets/qr_preset.dart';
import 'package:quail_flutter/src/presets/qr_presets.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// What a user chose in `QuailDesigner` (ADR 0060): preset shapes and
/// palette by name, and whether the payload's icon sits in the middle.
@immutable
final class QuailDesign {
  /// Creates a design.
  const factory({String shapes, String palette, bool icon}) = QuailDesign._;

  const new _({
    this.shapes = 'rounded',
    this.palette = 'midnight',
    this.icon = true,
  });

  /// Preset shapes, a name of `QrPresets.styles`.
  final String shapes;

  /// Preset palette, a name of `QrPresets.palettes`.
  final String palette;

  /// Whether to show the payload's drawn icon.
  final bool icon;

  /// The preset of [shapes] in [palette].
  QrPreset get preset => QrPresets.named('$shapes $palette');

  /// A copy with the given choices changed.
  QuailDesign copyWith({String? shapes, String? palette, bool? icon}) =>
      QuailDesign(
        shapes: shapes ?? this.shapes,
        palette: palette ?? this.palette,
        icon: icon ?? this.icon,
      );

  /// The code of [data] in this design.
  QuailCode code(String data) =>
      preset.code(data, logo: icon ? QuailLogo.forContent(data) : null);

  @override
  bool operator ==(Object other) =>
      other is QuailDesign &&
      other.shapes == shapes &&
      other.palette == palette &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(shapes, palette, icon);
}

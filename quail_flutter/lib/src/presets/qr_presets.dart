import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/presets/preset_palettes.dart';
import 'package:quail_flutter/src/presets/preset_styles.dart';
import 'package:quail_flutter/src/presets/qr_preset.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// The preset library (ADR 0042): every style of `presetStyles` in every
/// palette of `presetPalettes`, 50 looks, each tested to scan.
abstract final class QrPresets {
  /// Every preset, style by style.
  static final List<QrPreset> all = [
    for (final MapEntry(key: style, value: shapes) in presetStyles.entries)
      for (final MapEntry(key: palette, value: (brush, ground))
          in presetPalettes.entries)
        QrPreset(
          name: '$style $palette',
          style: shapes,
          brushes: QuailBrushes(foreground: brush),
          background: QuailBackground(brush: SolidBrush(ground)),
        ),
  ];

  /// The style names, such as `dots`.
  static Iterable<String> get styles => presetStyles.keys;

  /// The palette names, such as `sunset`.
  static Iterable<String> get palettes => presetPalettes.keys;

  /// The preset named [name], such as `dots sunset`.
  static QrPreset named(String name) => all.firstWhere(
    (p) => p.name == name,
    orElse: () => throw ArgumentError.value(name, 'name', 'no such preset'),
  );
}

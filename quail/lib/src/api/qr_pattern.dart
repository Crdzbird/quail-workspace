import 'package:meta/meta.dart';
import 'package:quail/src/api/qr_pattern_style.dart';

/// A pattern drawn over the modules (ADR 0029): each line of [style]
/// becomes a ribbon whose width follows the module under it, [light] of
/// the line spacing over light modules and [dark] over dark ones.
@immutable
final class QrPattern {
  /// Creates a pattern. [pitch] is the distance between lines (or dots)
  /// in modules, 0.25 to 1; [light] and [dark] are 0 to 1.2. The defaults
  /// are inside the safe envelope for every style; see
  /// `docs/safe-envelope.md` for the rest.
  const factory({
    required QrPatternStyle style,
    double pitch,
    double light,
    double dark,
    bool patternedFinders,
  }) = QrPattern._;

  const new _({
    required this.style,
    this.pitch = 0.25,
    this.light = 0.12,
    this.dark = 1.05,
    this.patternedFinders = false,
  });

  /// The lines or dots.
  final QrPatternStyle style;

  /// Distance between lines or dots, in modules.
  final double pitch;

  /// Ribbon width over light modules, a share of the line spacing.
  final double light;

  /// Ribbon width over dark modules, a share of the line spacing.
  final double dark;

  /// Whether the pattern also runs over finder and alignment patterns,
  /// whose eye shapes stay on top.
  final bool patternedFinders;

  @override
  bool operator ==(Object other) =>
      other is QrPattern &&
      other.style == style &&
      other.pitch == pitch &&
      other.light == light &&
      other.dark == dark &&
      other.patternedFinders == patternedFinders;

  @override
  int get hashCode => Object.hash(style, pitch, light, dark, patternedFinders);
}

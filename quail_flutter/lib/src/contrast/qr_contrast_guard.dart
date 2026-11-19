import 'package:flutter/foundation.dart';
import 'package:quail_flutter/src/contrast/contrast_report.dart';

/// Settings of the contrast guard (R4).
@immutable
final class QrContrastGuard {
  /// Creates guard settings.
  const factory({
    double threshold,
    bool adjust,
    ValueChanged<QrContrastReport>? onReport,
  }) = QrContrastGuard._;

  const new _({this.threshold = 3, this.adjust = true, this.onReport});

  /// Contrast ratio the guard asks for (WCAG, 1 to 21).
  final double threshold;

  /// Lay a white veil over an image background that is too dark.
  final bool adjust;

  /// Receives the guard's report after each change.
  final ValueChanged<QrContrastReport>? onReport;

  @override
  bool operator ==(Object other) =>
      other is QrContrastGuard &&
      other.threshold == threshold &&
      other.adjust == adjust &&
      other.onReport == onReport;

  @override
  int get hashCode => Object.hash(threshold, adjust, onReport);
}

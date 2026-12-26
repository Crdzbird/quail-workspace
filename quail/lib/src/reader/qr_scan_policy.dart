import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reader/qr_selection.dart';

/// Cross-frame rules for a scan (R16).
final class QrScanPolicy with KeyedValue {
  /// Creates a policy.
  const factory({
    QrSelection selection,
    int requireConsecutive,
    int lostAfter,
    Duration cooldown,
    bool once,
  }) = QrScanPolicy._;

  const new _({
    this.selection = QrSelection.all,
    this.requireConsecutive = 1,
    this.lostAfter = 5,
    this.cooldown = const Duration(seconds: 2),
    this.once = false,
  }) : assert(requireConsecutive >= 1, 'requireConsecutive >= 1'),
       assert(lostAfter >= 1, 'lostAfter >= 1');

  /// Which codes of a frame count.
  final QrSelection selection;

  /// Consecutive frames a code must appear in before it is reported.
  final int requireConsecutive;

  /// Frames without a code after which it is lost.
  final int lostAfter;

  /// A lost code that returns within this time is updated, not reported
  /// as new again (debounce).
  final Duration cooldown;

  /// Report only the first code, until the tracker is reset.
  final bool once;

  @override
  Object get valueKey =>
      (selection, requireConsecutive, lostAfter, cooldown, once);
}

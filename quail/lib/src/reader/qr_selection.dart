import 'package:meta/meta.dart';
import 'package:quail/src/reader/qr_rect.dart';
import 'package:quail/src/reader/qr_selection_kind.dart';

/// A selection policy for the codes of one frame (R16).
@immutable
final class QrSelection {
  /// Creates a policy of [kind]; [window] is used by `insideWindow`.
  const factory(QrSelectionKind kind, {QrRect? window}) = QrSelection._;

  /// Codes whose centre lies inside [window], in source pixels.
  const factory inside(QrRect window) = QrSelection._inside;

  const new _(this.kind, {this.window});

  const new _inside(QrRect this.window) : kind = QrSelectionKind.insideWindow;

  /// The first code found.
  static const QrSelection first = QrSelection(QrSelectionKind.first);

  /// Every code.
  static const QrSelection all = QrSelection(QrSelectionKind.all);

  /// The code nearest the frame's centre.
  static const QrSelection nearestToCenter = QrSelection(
    QrSelectionKind.nearestToCenter,
  );

  /// The largest code.
  static const QrSelection largest = QrSelection(QrSelectionKind.largest);

  /// The policy.
  final QrSelectionKind kind;

  /// The window of `insideWindow`.
  final QrRect? window;
}

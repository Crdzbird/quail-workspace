import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reader/qr_rect.dart';
import 'package:quail/src/reader/qr_selection_kind.dart';

/// A selection policy for the codes of one frame (R16).
final class QrSelection with KeyedValue {
  /// Codes whose centre lies inside [window], in source pixels.
  const factory inside(QrRect window) = QrSelection._inside;

  const new _(this.kind) : window = null;

  const new _inside(QrRect this.window) : kind = QrSelectionKind.insideWindow;

  /// The first code found.
  static const QrSelection first = QrSelection._(QrSelectionKind.first);

  /// Every code.
  static const QrSelection all = QrSelection._(QrSelectionKind.all);

  /// The code nearest the frame's centre.
  static const QrSelection nearestToCenter = QrSelection._(
    QrSelectionKind.nearestToCenter,
  );

  /// The largest code.
  static const QrSelection largest = QrSelection._(QrSelectionKind.largest);

  /// The policy.
  final QrSelectionKind kind;

  /// The window of `insideWindow`.
  final QrRect? window;

  @override
  Object get valueKey => (kind, window);
}

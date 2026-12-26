import 'package:meta/meta.dart';
import 'package:quail_trust/src/read_share.dart';

/// One share of a split payload (ADR 0084): which split it belongs to,
/// how many shares restore the payload and which one it is.
@immutable
final class QrShare {
  /// Creates a share.
  const factory({
    required int id,
    required int threshold,
    required int count,
    required int index,
    required List<int> values,
  }) = QrShare._;

  const new _({
    required this.id,
    required this.threshold,
    required this.count,
    required this.index,
    required this.values,
  });

  /// The split's random 32 bit id.
  final int id;

  /// Shares needed to restore the payload.
  final int threshold;

  /// Shares made.
  final int count;

  /// This share's number, 1 to [count].
  final int index;

  /// The share's values, one per byte of payload and tag.
  final List<int> values;

  /// [scanned] as a share, or null when it is not a valid one.
  static QrShare? parse(String scanned) => readShare(scanned).$2;

  /// Whether [other] comes from the same split as this share.
  bool sameSplit(QrShare other) =>
      other.id == id &&
      other.threshold == threshold &&
      other.count == count &&
      other.values.length == values.length;
}

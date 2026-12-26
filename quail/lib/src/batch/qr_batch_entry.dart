import 'package:meta/meta.dart';

/// One distinct code in a `QrBatch` (ADR 0044).
@immutable
final class QrBatchEntry {
  /// Creates an entry.
  const factory({
    required String key,
    required String text,
    required String format,
    required DateTime firstSeen,
    required DateTime lastSeen,
    int count,
  }) = QrBatchEntry._;

  const new _({
    required this.key,
    required this.text,
    required this.format,
    required this.firstSeen,
    required this.lastSeen,
    this.count = 1,
  });

  /// Format and payload identity, as the tracker gives it.
  final String key;

  /// The payload as text, or empty for a binary payload.
  final String text;

  /// The format's name, such as `QR Code`.
  final String format;

  /// When the code was first scanned.
  final DateTime firstSeen;

  /// When the code was last scanned.
  final DateTime lastSeen;

  /// How many times the code was scanned.
  final int count;

  /// This entry scanned once more at [at].
  QrBatchEntry again(DateTime at) => QrBatchEntry(
    key: key,
    text: text,
    format: format,
    firstSeen: firstSeen,
    lastSeen: at,
    count: count + 1,
  );
}

import 'dart:collection';

import 'package:quail/src/batch/csv_cell.dart';
import 'package:quail/src/batch/qr_batch_entry.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/select_results.dart';

/// The codes of a batch scan (ADR 0044): each distinct code once, in the
/// order first scanned, with how often and when it was seen.
final class QrBatch {
  /// Creates an empty batch; [clock] gives the time of each scan.
  factory({DateTime Function() clock}) = QrBatch._;

  new _({this.clock = DateTime.now});

  /// The time of each scan.
  final DateTime Function() clock;

  final LinkedHashMap<String, QrBatchEntry> _entries = LinkedHashMap();

  /// The distinct codes, first scanned first.
  List<QrBatchEntry> get entries => List.unmodifiable(_entries.values);

  /// Number of distinct codes.
  int get length => _entries.length;

  /// Adds [result], from the camera (`TrackedCode.result`) or an image;
  /// true when it was not in the batch yet.
  bool add(QrReadResult result) {
    final now = clock();
    final key = resultKey(result);
    final known = _entries[key];
    if (known != null) {
      _entries[key] = known.again(now);
      return false;
    }
    _entries[key] = QrBatchEntry(
      key: key,
      text: result.text ?? '',
      format: result.info.formatName,
      firstSeen: now,
      lastSeen: now,
    );
    return true;
  }

  /// Removes the code with [key].
  void remove(String key) => _entries.remove(key);

  /// Empties the batch.
  void clear() => _entries.clear();

  /// The batch as CSV with a header row: text, format, count, first and
  /// last scan in ISO 8601 UTC.
  String toCsv() => [
    'text,format,count,first_seen,last_seen',
    for (final e in _entries.values)
      [
        csvCell(e.text),
        csvCell(e.format),
        '${e.count}',
        e.firstSeen.toUtc().toIso8601String(),
        e.lastSeen.toUtc().toIso8601String(),
      ].join(','),
  ].join('\r\n');
}

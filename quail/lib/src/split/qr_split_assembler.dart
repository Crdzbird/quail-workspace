import 'package:quail/src/reader/qr_read_result.dart';

/// Puts split codes back together (ADR 0056): give it every result the
/// scanner reads, in any order and with repeats; it returns the whole text
/// once the last missing part of a sequence arrives.
final class QrSplitAssembler {
  /// Creates an empty assembler.
  factory() = QrSplitAssembler._;

  new _();

  final Map<String, Map<int, String>> _parts = {};
  final Map<String, int> _counts = {};

  /// Parts read and parts in all, per sequence id.
  Map<String, (int, int)> get progress => {
    for (final MapEntry(:key, :value) in _counts.entries)
      key: (_parts[key]?.length ?? 0, value),
  };

  /// Adds [result]; returns the whole text when it completes a sequence,
  /// else null. Results that are not split codes are ignored.
  String? add(QrReadResult result) {
    final sa = result.info.structuredAppend;
    final text = result.text;
    if (sa == null || text == null || sa.count < 1) {
      return null;
    }
    final parts = _parts.putIfAbsent(sa.id, () => {})..[sa.index] = text;
    _counts[sa.id] = sa.count;
    if (parts.length < sa.count) {
      return null;
    }
    return [for (var i = 0; i < sa.count; i++) parts[i] ?? ''].join();
  }
}

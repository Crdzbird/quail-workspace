import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/qr_scan_policy.dart';
import 'package:quail/src/reader/scan_event.dart';
import 'package:quail/src/reader/select_results.dart';
import 'package:quail/src/reader/tracked_entry.dart';

Duration Function() _clock() {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
}

/// Turns decoded frames into lifecycle events under a [QrScanPolicy]:
/// confirmation, dedupe by payload, cooldown, once mode and loss (R16).
final class ScanTracker {
  /// Creates a tracker; [now] gives the time used for cooldowns.
  factory({QrScanPolicy policy, Duration Function()? now}) = ScanTracker._;

  new _({this.policy = const QrScanPolicy(), Duration Function()? now})
    : _now = now ?? _clock();

  /// The rules.
  final QrScanPolicy policy;

  final Duration Function() _now;
  final Map<String, TrackedEntry> _codes = {};
  final Map<String, Duration> _lostAt = {};
  int _index = -1;
  String? _onlyKey;

  /// Forgets every code, cooldown and once-mode choice.
  void reset() {
    _codes.clear();
    _lostAt.clear();
    _onlyKey = null;
  }

  /// The events that [frame] causes, starting with [FrameScanned].
  List<ScanEvent> add(QrScanFrame frame) {
    _index++;
    final now = _now();
    final events = <ScanEvent>[FrameScanned(frame)];
    final valid = frame.results.where((r) => r.isValid).toList();
    final size = (width: frame.width, height: frame.height);
    for (final r in selectResults(valid, policy.selection, size: size)) {
      events.addAll([?_see(resultKey(r), r, now)]);
    }
    for (final code in _codes.values.toList()) {
      code.fresh = code.lastSeen == _index;
      if (_index - code.lastSeen < policy.lostAfter) {
        continue;
      }
      _codes.remove(code.key);
      if (code.confirmed) {
        _lostAt[code.key] = now;
        events.add(CodeLost(code.snapshot));
      }
    }
    return events;
  }

  ScanEvent? _see(String key, QrReadResult result, Duration now) {
    final only = _onlyKey;
    if (policy.once && only != null && only != key) {
      return null;
    }
    final known = _codes[key];
    if (known != null && known.lastSeen == _index) {
      return null;
    }
    final code = known ?? (_codes[key] = TrackedEntry(key, result, _index));
    final moved =
        known != null &&
        known.result.corners.indexed.any((e) => e.$2 != result.corners[e.$1]);
    if (known != null) {
      code
        ..hits = known.lastSeen == _index - 1 ? known.hits + 1 : 1
        ..lastSeen = _index
        ..result = result;
    }
    if (code.confirmed) {
      return moved ? CodeUpdated(code.snapshot) : null;
    }
    if (code.hits < policy.requireConsecutive) {
      return null;
    }
    code.confirmed = true;
    _onlyKey = key;
    final lost = _lostAt.remove(key);
    final returning = lost != null && now - lost < policy.cooldown;
    return returning ? CodeUpdated(code.snapshot) : CodeAppeared(code.snapshot);
  }
}

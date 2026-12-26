import 'package:quail/src/reader/frame_hints.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/scan_hint.dart';

/// Debounces scan hints across frames (R18): a hint shows once its
/// condition held for `holdFrames` frames in a row (three times as long
/// for [ScanHint.tryOtherLens]) and goes as soon as it stops.
final class ScanHintAdvisor {
  /// Creates an advisor.
  factory({QrHintPolicy policy}) = ScanHintAdvisor._;

  new _({this.policy = const QrHintPolicy()});

  /// The thresholds.
  final QrHintPolicy policy;

  final Map<ScanHint, int> _streak = {};

  double? _zoom;

  /// The zoom factor suggested by the latest frame, if any.
  double? get zoom => _zoom;

  /// The hints active after [frame].
  Set<ScanHint> add(QrScanFrame frame) {
    final now = frameHints(frame, policy);
    _zoom = now.zoom;
    for (final hint in ScanHint.values) {
      _streak[hint] = now.hints.contains(hint) ? (_streak[hint] ?? 0) + 1 : 0;
    }
    return {
      for (final hint in ScanHint.values)
        if ((_streak[hint] ?? 0) >=
            policy.holdFrames * (hint == ScanHint.tryOtherLens ? 3 : 1))
          hint,
    };
  }
}

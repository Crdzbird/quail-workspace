import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';

/// Watches a live scanner for codes stuck over other codes (ADR 0074): it
/// keeps the latest camera frame and, the first time each payload is read,
/// runs [QrStickerCheck] on that frame; [check] holds the latest result.
/// The check reads the frame several times on the calling isolate, so it
/// runs once per new payload, not on every frame.
final class StickerGuard {
  /// Starts watching [controller]; call [dispose] when done.
  factory of(ScannerController controller) {
    final guard = StickerGuard._(controller);
    guard._frames = controller.source.frames.listen((f) => guard._latest = f);
    controller.frame.addListener(guard._onFrame);
    return guard;
  }

  new _(this.controller);

  /// The scanner watched.
  final ScannerController controller;

  /// The check of the newest payload, or null before the first one.
  final ValueNotifier<QrStickerCheck?> check = ValueNotifier(null);

  final Set<String> _seen = {};
  FrameView? _latest;
  StreamSubscription<FrameView>? _frames;

  void _onFrame() {
    final photo = _latest;
    final results = controller.frame.value?.results ?? const [];
    final fresh = [
      for (final r in results)
        if (r.text case final t? when r.error == QrReadError.none)
          if (_seen.add(t)) t,
    ];
    if (photo == null || fresh.isEmpty) return;
    check.value = QrStickerCheck.of(photo);
  }

  /// Stops watching and releases [check].
  Future<void> dispose() async {
    controller.frame.removeListener(_onFrame);
    await _frames?.cancel();
    check.dispose();
  }
}

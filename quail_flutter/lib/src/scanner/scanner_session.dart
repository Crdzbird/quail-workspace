import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/frame_filter.dart';
import 'package:quail_flutter/src/scanner/scan_assist.dart';

/// The running part of a scanner: reads frames through a reader and
/// turns the results into the frame, hint and event outputs (ADR 0020).
final class ScannerSession {
  /// Creates the outputs, sending events to [events]; `run` starts
  /// reading.
  factory(StreamController<ScanEvent> events) = ScannerSession._;

  new _(this.events);

  /// The latest frame read.
  final ValueNotifier<QrScanFrame?> frame = ValueNotifier(null);

  /// The hints in force.
  final ValueNotifier<Set<ScanHint>> hints = ValueNotifier(const {});

  /// Where events go.
  final StreamController<ScanEvent> events;

  /// Turns frames into events.
  ScanTracker tracker = ScanTracker();

  /// Debounces hints.
  ScanHintAdvisor advisor = ScanHintAdvisor();

  /// The crop applied to every frame, in frame pixels.
  QrRect? crop;

  /// Drops results outside a non-rectangular window.
  bool Function(QrReadResult result)? keep;

  /// While true, frames are read but not reported.
  bool frozen = false;

  StreamSubscription<QrScanFrame>? _run;
  ScanAssist? _assist;

  /// Starts reading [source] with [reader]; errors go to [onError].
  void run(
    QuailReader reader,
    FrameSource source,
    void Function(Object error) onError,
  ) {
    _assist = ScanAssist(source);
    _run = reader
        .scan(source.frames.map((f) => f.withCrop(crop ?? f.crop)))
        .listen(add, onError: onError);
  }

  /// Stops reading and forgets tracked codes and hints.
  Future<void> halt() async {
    await _run?.cancel();
    _run = null;
    tracker.reset();
    advisor = ScanHintAdvisor(policy: advisor.policy);
    hints.value = const {};
  }

  /// Holds or releases [source]'s preview and the reporting.
  Future<void> freeze(FrameSource source, {required bool on}) async {
    frozen = on;
    final control = switch (source) {
      final FreezeControl c => c,
      _ => null,
    };
    await (on ? control?.freeze() : control?.unfreeze());
    if (!on) {
      tracker.reset();
    }
  }

  /// Reports [raw] unless frozen.
  void add(QrScanFrame raw) {
    if (frozen) {
      return;
    }
    final filter = keep;
    final scan = filter == null ? raw : filterFrame(raw, filter);
    frame.value = scan;
    final now = advisor.add(scan);
    if (!setEquals(now, hints.value)) {
      hints.value = now;
    }
    _assist?.apply(advisor, now);
    tracker.add(scan).forEach(events.add);
  }
}

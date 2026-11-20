import 'dart:ui';

import 'package:quail_flutter/quail_flutter.dart';

int _q(List<int> sorted, double q) =>
    sorted.isEmpty ? 0 : sorted[((sorted.length - 1) * q).round()];

/// The numbers recorded by the camera scan test.
Map<String, Object?> cameraStats({
  required String state,
  required double seconds,
  required int delivered,
  required List<QrScanFrame> scans,
  required Set<String> layouts,
  required Set<int> rotations,
  required List<FrameTiming> timings,
  required Duration? firstCode,
}) {
  final decode = [for (final s in scans) s.elapsed.inMicroseconds]..sort();
  final build = [for (final t in timings) t.buildDuration.inMicroseconds]
    ..sort();
  final raster = [for (final t in timings) t.rasterDuration.inMicroseconds]
    ..sort();
  return {
    'state': state,
    'seconds': seconds,
    'frames_delivered': delivered,
    'delivered_fps': delivered / seconds,
    'frames_decoded': scans.length,
    'decoded_fps': scans.length / seconds,
    'dropped_reported': scans.fold<int>(0, (s, f) => s + f.dropped),
    'decode_us_p50': _q(decode, 0.5),
    'decode_us_p95': _q(decode, 0.95),
    'layouts': layouts.toList(),
    'rotations': rotations.toList(),
    'codes_seen': scans.where((s) => s.results.isNotEmpty).length,
    'first_code_ms': firstCode?.inMilliseconds,
    'ui_frames': timings.length,
    'build_us_p50': _q(build, 0.5),
    'build_us_p95': _q(build, 0.95),
    'raster_us_p50': _q(raster, 0.5),
    'raster_us_p95': _q(raster, 0.95),
    'ui_frames_over_16ms': timings
        .where(
          (t) =>
              t.buildDuration + t.rasterDuration >
              const Duration(milliseconds: 16),
        )
        .length,
  };
}

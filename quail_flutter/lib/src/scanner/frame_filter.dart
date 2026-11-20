import 'package:quail/quail.dart';

/// [frame] keeping only the results [keep] accepts.
QrScanFrame filterFrame(
  QrScanFrame frame,
  bool Function(QrReadResult result) keep,
) => QrScanFrame(
  results: [
    for (final r in frame.results)
      if (keep(r)) r,
  ],
  frameId: frame.frameId,
  elapsed: frame.elapsed,
  passes: frame.passes,
  detected: frame.detected,
  width: frame.width,
  height: frame.height,
  timestamp: frame.timestamp,
  dropped: frame.dropped,
  quality: frame.quality,
);

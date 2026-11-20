import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/measure_frame.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/read_pass.dart';
import 'package:quail/src/reader/read_results.dart';

/// Runs [pipeline] over [pixels] (already in native memory) laid out as
/// [frame], escalating as the pipeline allows (R15).
QrScanFrame decodeNative(
  NativeFrame pixels,
  FrameView frame,
  QrReadPipeline pipeline, {
  bool charsetFallback = false,
}) {
  final watch = Stopwatch()..start();
  var results = <QrReadResult>[];
  var detected = false;
  var passes = 0;
  for (final (i, asked) in pipeline.passes.indexed) {
    final last = i == pipeline.passes.length - 1;
    final gate = pipeline.escalateOnDetection && !last;
    final all = parseReadResults(
      readPass(pixels, frame, gate ? asked.withErrors() : asked),
      frame,
      charsetFallback: charsetFallback,
    );
    passes++;
    detected = detected || all.isNotEmpty;
    results = [
      for (final r in all)
        if (r.isValid || asked.returnErrors) r,
    ];
    final decoded = all.any((r) => r.isValid);
    final seen = all.any((r) => !r.isValid);
    if (decoded || last || watch.elapsed >= pipeline.budget) {
      break;
    }
    if (gate && !seen) {
      break;
    }
  }
  return QrScanFrame(
    results: results,
    frameId: frame.frameId,
    timestamp: frame.timestamp,
    elapsed: watch.elapsed,
    passes: passes,
    detected: detected,
    width: frame.width,
    height: frame.height,
    quality: pipeline.measureQuality ? measureNative(pixels, frame) : null,
  );
}

/// Reads [frame] on the calling isolate: copies its pixels once into
/// native memory, runs [pipeline] and frees the copy. Use `QuailReader` to
/// keep decoding off the UI isolate.
QrScanFrame decodeFrame(
  FrameView frame, {
  QrReadPipeline pipeline = QrReadPipeline.balanced,
  bool charsetFallback = false,
}) {
  final pixels = NativeFrame.copy(frame);
  try {
    return decodeNative(
      pixels,
      frame,
      pipeline,
      charsetFallback: charsetFallback,
    );
  } finally {
    pixels.free();
  }
}

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/measure_frame.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/pipeline_run.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/read_pass.dart';

/// Runs [pipeline] over [pixels] (already in native memory) laid out as
/// [frame], escalating as the pipeline allows (R15).
QrScanFrame decodeNative(
  NativeFrame pixels,
  FrameView frame,
  QrReadPipeline pipeline, {
  bool charsetFallback = false,
}) {
  final run = PipelineRun(frame, pipeline, charsetFallback: charsetFallback);
  for (var options = run.next; options != null; options = run.next) {
    run.feed(readPass(pixels, frame, options));
  }
  return run.finish(
    pipeline.measureQuality ? measureNative(pixels, frame) : null,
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

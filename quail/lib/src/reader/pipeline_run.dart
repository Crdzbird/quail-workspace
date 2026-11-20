import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_frame_quality.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/read_results.dart';

/// One run of a pipeline over a frame (R15): asks for the options of each
/// pass in turn and decides when to stop, so a synchronous loop on native
/// targets and an asynchronous one on the web share the escalation rules.
final class PipelineRun {
  /// Starts a run of [pipeline] over [frame].
  factory(FrameView frame, QrReadPipeline pipeline, {bool charsetFallback}) =
      PipelineRun._;

  new _(this.frame, this.pipeline, {this.charsetFallback = false})
    : _done = pipeline.passes.isEmpty;

  /// The frame being read (its layout; the pixels may live elsewhere).
  final FrameView frame;

  /// The pipeline.
  final QrReadPipeline pipeline;

  /// Whether character set guesses are allowed (ADR 0012).
  final bool charsetFallback;

  final Stopwatch _watch = Stopwatch()..start();
  var _results = <QrReadResult>[];
  var _index = 0;
  var _passes = 0;
  var _detected = false;
  bool _done;

  bool get _last => _index == pipeline.passes.length - 1;

  bool get _gate => pipeline.escalateOnDetection && !_last;

  /// The options of the next pass, or null when the run is over.
  QrReadOptions? get next => _done
      ? null
      : _gate
      ? pipeline.passes[_index].withErrors()
      : pipeline.passes[_index];

  /// Takes the raw result buffer of the pass [next] asked for.
  void feed(Uint8List raw) {
    final asked = pipeline.passes[_index];
    final all = parseReadResults(raw, frame, charsetFallback: charsetFallback);
    _passes++;
    _detected = _detected || all.isNotEmpty;
    _results = [
      for (final r in all)
        if (r.isValid || asked.returnErrors) r,
    ];
    final decoded = all.any((r) => r.isValid);
    final seen = all.any((r) => !r.isValid);
    _done =
        decoded ||
        _last ||
        _watch.elapsed >= pipeline.budget ||
        (_gate && !seen);
    _index++;
  }

  /// The result of the run, with the frame's [quality] when measured.
  QrScanFrame finish(QrFrameQuality? quality) => QrScanFrame(
    results: _results,
    frameId: frame.frameId,
    timestamp: frame.timestamp,
    elapsed: _watch.elapsed,
    passes: _passes,
    detected: _detected,
    width: frame.width,
    height: frame.height,
    quality: quality,
  );
}

import 'dart:async';

import 'package:quail/src/core/web/worker_call.dart';
import 'package:quail/src/core/web/worker_channel.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/pipeline_run.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_reader_backend.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/reader_transport.dart';

/// Decodes in a dedicated Web Worker that runs its own instance of the
/// core (ADR 0023). The pipeline runs here; each pass is one message.
final class WorkerTransport implements ReaderTransport {
  new _(this._channel);

  /// Starts the worker at the `worker` URL of [urls]; see
  /// [WorkerChannel.start].
  static Future<WorkerTransport> start(
    ({Uri script, Uri wasm, Uri worker}) urls,
  ) async => WorkerTransport._(await WorkerChannel.start(urls));

  final WorkerChannel _channel;
  final Set<Future<void>> _inFlight = {};
  QrReadPipeline _pipeline = QrReadPipeline.balanced;
  var _charsetFallback = false;

  @override
  QrReaderBackend get backend => QrReaderBackend.worker;

  @override
  void configure(QrReadPipeline pipeline, {required bool charsetFallback}) {
    _pipeline = pipeline;
    _charsetFallback = charsetFallback;
  }

  @override
  Future<QrScanFrame> decode(FrameView frame) {
    final result = _decode(frame);
    final settled = result.then<void>((_) {}, onError: (_) {});
    _inFlight.add(settled);
    unawaited(settled.whenComplete(() => _inFlight.remove(settled)));
    return result;
  }

  Future<QrScanFrame> _decode(FrameView frame) async {
    final pipeline = _pipeline;
    final run = PipelineRun(frame, pipeline, charsetFallback: _charsetFallback);
    for (var o = run.next; o != null; o = run.next) {
      run.feed(await workerRead(_channel.send, frame, o));
    }
    return run.finish(
      pipeline.measureQuality
          ? await workerMeasure(_channel.send, frame)
          : null,
    );
  }

  @override
  Future<void> close() async {
    await Future.wait([..._inFlight]);
    _channel.terminate();
  }
}

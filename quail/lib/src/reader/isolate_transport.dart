import 'dart:async';
import 'dart:isolate';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_reader_backend.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/reader_replies.dart';
import 'package:quail/src/reader/reader_transport.dart';
import 'package:quail/src/reader/reader_worker.dart';

/// Decodes on one long-lived worker isolate (ADR 0008). Pixels are copied
/// once into C memory, whose address the worker reads and frees.
final class IsolateTransport implements ReaderTransport {
  new _(this._isolate, this._worker, this._replies, this._pending);

  /// Starts the worker isolate.
  static Future<IsolateTransport> spawn() async {
    final replies = ReceivePort();
    final pending = <int, Completer<QrScanFrame>>{};
    final worker = Completer<SendPort>();
    replies.listen(replyHandler(pending, worker));
    final isolate = await Isolate.spawn(readerWorker, replies.sendPort);
    return IsolateTransport._(isolate, await worker.future, replies, pending);
  }

  final Isolate _isolate;
  final SendPort _worker;
  final ReceivePort _replies;
  final Map<int, Completer<QrScanFrame>> _pending;
  int _next = 0;

  @override
  QrReaderBackend get backend => QrReaderBackend.isolate;

  @override
  void configure(QrReadPipeline pipeline, {required bool charsetFallback}) =>
      _worker.send((pipeline: pipeline, charsetFallback: charsetFallback));

  @override
  Future<QrScanFrame> decode(FrameView frame) {
    final pixels = NativeFrame.copy(frame);
    final id = _next++;
    final done = Completer<QrScanFrame>();
    _pending[id] = done;
    _worker.send((
      id: id,
      address: pixels.address,
      length: pixels.length,
      layout: frame.withoutPixels(),
    ));
    return done.future;
  }

  @override
  Future<void> close() async {
    await Future.wait([
      for (final done in _pending.values)
        done.future.then((_) {}, onError: (_) {}),
    ]);
    final exited = ReceivePort();
    _isolate.addOnExitListener(exited.sendPort);
    _worker.send(null);
    await exited.first;
    exited.close();
    _replies.close();
  }
}

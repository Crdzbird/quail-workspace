import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/latest_wins.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/reader_replies.dart';
import 'package:quail/src/reader/reader_worker.dart';

/// Turns encoded image bytes into a frame (for example with a platform
/// codec); `QuailReader` stays free of image codecs.
typedef QrImageDecoder = Future<FrameView> Function(Uint8List encoded);

/// The headless reader (R13): decodes on its own worker isolate so the
/// calling isolate never blocks (ADR 0008).
final class QuailReader {
  new _(this._isolate, this._worker, this._replies, this._pending);

  /// Starts a reader with [pipeline]; [charsetFallback] allows character
  /// set guesses for text without ECI that is not UTF-8 (ADR 0012).
  static Future<QuailReader> spawn({
    QrReadPipeline pipeline = QrReadPipeline.balanced,
    bool charsetFallback = false,
  }) async {
    final replies = ReceivePort();
    final pending = <int, Completer<QrScanFrame>>{};
    final worker = Completer<SendPort>();
    replies.listen(replyHandler(pending, worker));
    final isolate = await Isolate.spawn(readerWorker, replies.sendPort);
    final reader = QuailReader._(isolate, await worker.future, replies, pending)
      ..configure(pipeline, charsetFallback: charsetFallback);
    return reader;
  }

  final Isolate _isolate;
  final SendPort _worker;
  final ReceivePort _replies;
  final Map<int, Completer<QrScanFrame>> _pending;
  int _next = 0;
  bool _closed = false;

  /// Whether [close] was called.
  bool get isClosed => _closed;

  /// Changes the pipeline from the next frame on, without restarting.
  void configure(QrReadPipeline pipeline, {bool charsetFallback = false}) =>
      _worker.send((pipeline: pipeline, charsetFallback: charsetFallback));

  /// Decodes [frame]. Its pixels are copied once into native memory and
  /// owned by the worker from then on.
  Future<QrScanFrame> decode(FrameView frame) {
    if (_closed) {
      return Future.error(StateError('QuailReader is closed.'));
    }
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

  /// Decodes encoded image [bytes] turned into a frame by [decoder].
  Future<QrScanFrame> decodeImage(Uint8List bytes, QrImageDecoder decoder) =>
      decoder(bytes).then(decode);

  /// Decodes a live stream with latest-frame-wins back-pressure;
  /// cancelling the subscription stops reading [frames].
  Stream<QrScanFrame> scan(Stream<FrameView> frames) =>
      LatestWins(decode).bind(frames);

  /// Finishes the frames already sent, then stops the worker; later calls
  /// fail.
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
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

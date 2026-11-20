import 'dart:async';
import 'dart:typed_data';

import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/latest_wins.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_reader_backend.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/reader_transport.dart';
import 'package:quail/src/reader/transport_native.dart'
    if (dart.library.js_interop) 'package:quail/src/core/web/transport_web.dart'
    as platform;

/// Turns encoded image bytes into a frame (for example with a platform
/// codec); `QuailReader` stays free of image codecs.
typedef QrImageDecoder = Future<FrameView> Function(Uint8List encoded);

/// The headless reader (R13): decodes on its own worker isolate, or on the
/// web in a Web Worker with its own WASM module, so the calling code never
/// blocks (ADR 0008, ADR 0023).
final class QuailReader {
  new _(this._transport);

  /// Starts a reader with [pipeline]; [charsetFallback] allows character
  /// set guesses for text without ECI that is not UTF-8 (ADR 0012). On the
  /// web, call `Quail.initialize` first; without Worker support the reader
  /// decodes on the main thread at most ten frames a second.
  static Future<QuailReader> spawn({
    QrReadPipeline pipeline = QrReadPipeline.balanced,
    bool charsetFallback = false,
  }) async =>
      QuailReader._(await platform.spawnTransport())
        ..configure(pipeline, charsetFallback: charsetFallback);

  final ReaderTransport _transport;
  bool _closed = false;

  /// Whether [close] was called.
  bool get isClosed => _closed;

  /// Where frames are decoded.
  QrReaderBackend get backend => _transport.backend;

  /// Changes the pipeline from the next frame on, without restarting.
  void configure(QrReadPipeline pipeline, {bool charsetFallback = false}) =>
      _transport.configure(pipeline, charsetFallback: charsetFallback);

  /// Decodes [frame]. Its pixels are copied once and owned by the worker
  /// from then on.
  Future<QrScanFrame> decode(FrameView frame) => _closed
      ? Future.error(StateError('QuailReader is closed.'))
      : _transport.decode(frame);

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
    await _transport.close();
  }
}

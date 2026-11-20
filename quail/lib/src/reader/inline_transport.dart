import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_reader_backend.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/reader_transport.dart';

/// Decodes on the page's main thread when no Worker can start (ADR 0023),
/// at most one frame per [interval] so the page keeps responding.
final class InlineTransport implements ReaderTransport {
  /// A transport that waits [interval] between frames.
  factory({Duration interval}) = InlineTransport._;

  new _({this.interval = const Duration(milliseconds: 100)});

  /// Shortest time between the starts of two decodes.
  final Duration interval;

  final Stopwatch _since = Stopwatch();
  QrReadPipeline _pipeline = QrReadPipeline.balanced;
  var _charsetFallback = false;
  Future<void> _queue = Future.value();

  @override
  QrReaderBackend get backend => QrReaderBackend.mainThread;

  @override
  void configure(QrReadPipeline pipeline, {required bool charsetFallback}) {
    _pipeline = pipeline;
    _charsetFallback = charsetFallback;
  }

  Future<QrScanFrame> _run(FrameView frame) async {
    final wait = _since.isRunning ? interval - _since.elapsed : Duration.zero;
    await Future<void>.delayed(wait.isNegative ? Duration.zero : wait);
    _since
      ..reset()
      ..start();
    return decodeFrame(
      frame,
      pipeline: _pipeline,
      charsetFallback: _charsetFallback,
    );
  }

  @override
  Future<QrScanFrame> decode(FrameView frame) {
    final result = _queue.then((_) => _run(frame));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<void> close() => _queue;
}

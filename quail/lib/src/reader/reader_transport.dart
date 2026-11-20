import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_reader_backend.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';

/// How a `QuailReader` gets frames decoded off the calling code's path.
abstract interface class ReaderTransport {
  /// Where decoding happens.
  QrReaderBackend get backend;

  /// Applies [pipeline] to the following frames.
  void configure(QrReadPipeline pipeline, {required bool charsetFallback});

  /// Decodes [frame].
  Future<QrScanFrame> decode(FrameView frame);

  /// Finishes pending frames and releases the transport.
  Future<void> close();
}

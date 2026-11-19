import 'dart:isolate';

import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

/// A frame handed to the worker: native pixels it now owns, and layout.
typedef WorkerFrame = ({int id, int address, int length, FrameView layout});

/// Reader settings sent to the worker.
typedef WorkerConfig = ({QrReadPipeline pipeline, bool charsetFallback});

/// Entry point of the reader's worker isolate (ADR 0008). Replies with its
/// own send port, then answers each [WorkerFrame] with `(id, result)` or
/// `(id, error)`, frees every frame it receives, and stops on `null`.
void readerWorker(SendPort replies) {
  final port = ReceivePort();
  replies.send(port.sendPort);
  var config = (pipeline: QrReadPipeline.balanced, charsetFallback: false);
  port.listen((message) {
    if (message == null) {
      port.close();
      return;
    }
    if (message is WorkerConfig) {
      config = message;
      return;
    }
    final frame = message as WorkerFrame;
    final pixels = NativeFrame(frame.address, frame.length);
    try {
      replies.send((
        frame.id,
        decodeNative(
          pixels,
          frame.layout,
          config.pipeline,
          charsetFallback: config.charsetFallback,
        ),
      ));
    } on Object catch (error) {
      replies.send((frame.id, error));
    } finally {
      pixels.free();
    }
  });
}

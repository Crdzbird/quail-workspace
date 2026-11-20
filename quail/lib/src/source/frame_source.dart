import 'package:quail/src/reader/frame_view.dart';

/// Where frames come from (R14, ADR 0019): a camera, a file, a recording
/// or a test. A source may also implement `TorchControl`, `ZoomControl`,
/// `FocusControl`, `LensControl` or `FreezeControl`; callers find out
/// with `is` checks.
abstract interface class FrameSource {
  /// Frames while the source runs. A broadcast stream: listening does not
  /// start the source and cancelling does not stop it.
  Stream<FrameView> get frames;

  /// Starts delivering frames; completes when the first can arrive.
  Future<void> start();

  /// Stops delivering frames; [start] may be called again.
  Future<void> stop();

  /// Releases the source for good.
  Future<void> dispose();
}

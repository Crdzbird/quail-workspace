part of 'scan_event.dart';

/// A frame was decoded; carries every selected result.
final class FrameScanned extends ScanEvent {
  /// Creates the event.
  const factory(QrScanFrame frame) = FrameScanned._;

  const new _(this.frame);

  /// The frame's results.
  final QrScanFrame frame;
}

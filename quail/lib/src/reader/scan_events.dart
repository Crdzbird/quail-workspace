import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_scan_policy.dart';
import 'package:quail/src/reader/quail_reader.dart';
import 'package:quail/src/reader/scan_event.dart';
import 'package:quail/src/reader/scan_tracker.dart';

/// Scans [frames] with [reader] and reports lifecycle events under
/// [policy] (R13, R16): every frame as [FrameScanned], then codes that
/// appear, move and get lost.
Stream<ScanEvent> scanEvents(
  QuailReader reader,
  Stream<FrameView> frames, {
  QrScanPolicy policy = const QrScanPolicy(),
}) {
  final tracker = ScanTracker(policy: policy);
  return reader.scan(frames).expand(tracker.add);
}

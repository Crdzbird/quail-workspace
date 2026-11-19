import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/tracked_code.dart';

part 'code_appeared.dart';
part 'code_lost.dart';
part 'code_updated.dart';
part 'frame_scanned.dart';

/// What a scan reports (R13, R16).
sealed class ScanEvent {
  const new();
}

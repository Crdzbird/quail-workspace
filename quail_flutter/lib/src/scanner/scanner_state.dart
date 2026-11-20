import 'package:quail_flutter/src/scanner/scanner_failure.dart';

part 'scanner_failed.dart';
part 'scanner_idle.dart';
part 'scanner_paused.dart';
part 'scanner_running.dart';
part 'scanner_starting.dart';

/// What a scanner is doing (ADR 0020).
sealed class ScannerState {
  const new();
}

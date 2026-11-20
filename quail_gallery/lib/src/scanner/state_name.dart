import 'package:quail_flutter/quail_flutter.dart';

/// A readable name for [state]; `runtimeType` is minified on the web.
String stateName(ScannerState state) => switch (state) {
  ScannerIdle() => 'idle',
  ScannerStarting() => 'starting',
  ScannerRunning() => 'running',
  ScannerPaused() => 'paused',
  ScannerFailed() => 'failed',
};

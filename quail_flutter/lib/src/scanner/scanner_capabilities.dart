import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';

/// The source's optional controls, null where it has none (ADR 0019).
extension ScannerCapabilities on ScannerController {
  /// The torch.
  TorchControl? get torch => switch (source) {
    final TorchControl c => c,
    _ => null,
  };

  /// The zoom.
  ZoomControl? get zoom => switch (source) {
    final ZoomControl c => c,
    _ => null,
  };

  /// Focus on a point.
  FocusControl? get focus => switch (source) {
    final FocusControl c => c,
    _ => null,
  };

  /// The lenses.
  LensControl? get lens => switch (source) {
    final LensControl c => c,
    _ => null,
  };
}

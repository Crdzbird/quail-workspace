import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/control_button.dart';
import 'package:quail_flutter/src/scanner/scanner_failure.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

/// The default view for states without a preview (ADR 0020): progress
/// while starting, an explanation and a retry after a failure, and the
/// image fallback when [onPick] is given.
final class ScannerMessage extends StatelessWidget {
  /// Creates the view.
  const factory(
    ScannerState state, {
    required VoidCallback onRetry,
    VoidCallback? onPick,
    Key? key,
  }) = ScannerMessage._;

  const new _(this.state, {required this.onRetry, this.onPick, super.key});

  /// The state shown.
  final ScannerState state;

  /// Starts the scanner again.
  final VoidCallback onRetry;

  /// Picks an image instead, if the app offers it.
  final VoidCallback? onPick;

  static String? _text(ScannerState state, ScannerStrings s) => switch (state) {
    ScannerIdle() => s.cameraOff,
    ScannerFailed(failure: CameraPermissionDenied(canAsk: true)) =>
      s.permissionNeeded,
    ScannerFailed(failure: CameraPermissionDenied()) => s.permissionOff,
    ScannerFailed(failure: CameraRestricted()) => s.restricted,
    ScannerFailed(failure: CameraMissing()) => s.noCamera,
    ScannerFailed(failure: SourceFailed()) => s.cameraFailed,
    ScannerStarting() || ScannerRunning() || ScannerPaused() => null,
  };

  @override
  Widget build(BuildContext context) {
    final strings = ScannerStrings.of(context);
    final text = _text(state, strings);
    if (text == null) {
      return Center(
        child: Text(
          strings.starting,
          style: const TextStyle(color: Color(0xFFFFFFFF)),
        ),
      );
    }
    final pick = onPick;
    final retry = switch (state) {
      ScannerFailed(failure: CameraRestricted() || CameraMissing()) => false,
      _ => true,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFFFFFF)),
            ),
            const SizedBox(height: 16),
            if (retry)
              ControlButton(label: strings.tryAgain, onPressed: onRetry),
            if (pick != null) ...[
              const SizedBox(height: 12),
              ControlButton(label: strings.pickImage, onPressed: pick),
            ],
          ],
        ),
      ),
    );
  }
}

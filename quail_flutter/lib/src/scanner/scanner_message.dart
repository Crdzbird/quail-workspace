import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/control_button.dart';
import 'package:quail_flutter/src/scanner/scanner_failure.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';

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

  static String? _text(ScannerState state) => switch (state) {
    ScannerIdle() => 'The camera is off.',
    ScannerFailed(failure: CameraPermissionDenied(canAsk: true)) =>
      'Camera access is needed to scan codes.',
    ScannerFailed(failure: CameraPermissionDenied()) =>
      'Camera access is off. Turn it on in Settings, then try again.',
    ScannerFailed(failure: CameraRestricted()) =>
      'Camera access is restricted on this device.',
    ScannerFailed(failure: CameraMissing()) => 'No camera was found.',
    ScannerFailed(failure: SourceFailed()) => 'The camera could not start.',
    ScannerStarting() || ScannerRunning() || ScannerPaused() => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = _text(state);
    if (text == null) {
      return const Center(
        child: Text(
          'Starting the camera',
          style: TextStyle(color: Color(0xFFFFFFFF)),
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
            if (retry) ControlButton(label: 'Try again', onPressed: onRetry),
            if (pick != null) ...[
              const SizedBox(height: 12),
              ControlButton(label: 'Pick an image', onPressed: pick),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';
import 'package:quail_flutter/src/scanner/scanner_feedback.dart';

/// Plays what [feedback] asks for when [code] is found: the success
/// animation on [success] (unless motion is [still]), haptics and sound,
/// then freezes [controller] if asked and reports the code.
Future<void> foundFeedback({
  required ScannerFeedback feedback,
  required AnimationController success,
  required ScannerController controller,
  required TrackedCode code,
  required bool still,
  void Function(TrackedCode code)? onDetect,
}) async {
  success.value = still ? 1 : 0;
  await (still ? null : success.forward());
  await (feedback.haptics ? HapticFeedback.mediumImpact() : null);
  feedback.onSound?.call();
  await (feedback.freezeOnResult ? controller.freeze() : null);
  onDetect?.call(code);
}

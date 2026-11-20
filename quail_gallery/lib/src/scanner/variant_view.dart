import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/scanner/headless_view.dart';
import 'package:quail_gallery/src/scanner/material_controls.dart';
import 'package:quail_gallery/src/scanner/scanner_variant.dart';

/// The widget for [variant] over [controller].
Widget variantView(
  ScannerVariant variant,
  ScannerController controller,
  void Function(TrackedCode code) onDetect,
) => switch (variant) {
  ScannerVariant.defaults => QuailScanner(
    key: const ValueKey('defaults'),
    controller: controller,
    onDetect: onDetect,
  ),
  ScannerVariant.follow => QuailScanner(
    key: const ValueKey('follow'),
    controller: controller,
    onDetect: onDetect,
    window: ScanWindow(
      shape: WindowShape.rounded(24),
      placement: ScanPlacement.followCode,
    ),
    overlays: const [
      Pulse(),
      CodeOutline(color: Color(0xFFFFC107)),
    ],
  ),
  ScannerVariant.custom => QuailScanner(
    key: const ValueKey('custom'),
    controller: controller,
    onDetect: onDetect,
    window: ScanWindow(
      shape: WindowShape.fromEye(const EyeStyle(shape: EyeShape.circle)),
      placement: ScanPlacement.draggable,
      extent: 0.6,
    ),
    overlays: const [
      DimOutside(color: Color(0xCC1A237E)),
      CornerBrackets(color: Color(0xFF80DEEA), length: 0.25),
      SuccessMorph(color: Color(0xFF80DEEA)),
    ],
    feedback: const ScannerFeedback(haptics: false),
    controlsBuilder: (context) => MaterialControls(controller),
    stateBuilder: (context, state) => Center(
      child: Text(
        'Scanner: ${state.runtimeType}',
        style: const TextStyle(color: Colors.white),
      ),
    ),
  ),
  ScannerVariant.headless => HeadlessView(controller, onDetect: onDetect),
};

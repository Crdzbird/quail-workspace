import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_camera/quail_camera.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/scanner/scanner_demo.dart';
import 'package:quail_gallery/src/scanner/scanner_variant.dart';
import 'package:quail_gallery/src/scanner/variant_view.dart';

/// State of [ScannerDemo]: one camera controller shared by the variants.
final class ScannerDemoState extends State<ScannerDemo> {
  final ScannerController _controller =
      ScannerController(source: CameraFrameSource())
        ..setHintPolicy(const QrHintPolicy(autoZoom: true, autoTorch: true))
        ..setPipeline(QrReadPipeline.styled.withFormats(compiledFormats()));
  ScannerVariant _variant = ScannerVariant.defaults;
  String _last = 'Point the camera at a QR, Data Matrix, Aztec or PDF417.';

  void _found(TrackedCode code) =>
      setState(() => _last = code.result.text ?? 'Binary payload');

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: SegmentedButton<ScannerVariant>(
          segments: [
            for (final v in ScannerVariant.values)
              ButtonSegment(value: v, label: Text(v.label)),
          ],
          selected: {_variant},
          onSelectionChanged: (s) => setState(() => _variant = s.single),
        ),
      ),
      Expanded(
        child: ColoredBox(
          color: Colors.black,
          child: variantView(_variant, _controller, _found),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(_last, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}

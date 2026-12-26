import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/control_button.dart';
import 'package:quail_flutter/src/scanner/control_glyph.dart';
import 'package:quail_flutter/src/scanner/scanner_capabilities.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';
import 'package:quail_flutter/src/scanner/zoom_bar.dart';

/// The default controls (ADR 0020): torch, lens switch, image pick and
/// zoom, each shown only when available.
final class ScannerControls extends StatefulWidget {
  /// Creates the controls for [controller].
  const factory(
    ScannerController controller, {
    Future<Uint8List?> Function()? onPickImage,
    Key? key,
  }) = ScannerControls._;

  const new _(this.controller, {this.onPickImage, super.key});

  /// What the controls act on.
  final ScannerController controller;

  /// Picks an image to read, if the app offers it.
  final Future<Uint8List?> Function()? onPickImage;

  @override
  State<ScannerControls> createState() => ScannerControlsState();
}

/// State of [ScannerControls].
final class ScannerControlsState extends State<ScannerControls> {
  Future<void> _act(Future<void> Function() action) async {
    await action();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final torch = c.torch;
    final lens = c.lens;
    final zoom = c.zoom;
    final pick = widget.onPickImage;
    final strings = ScannerStrings.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (zoom != null && zoom.maxZoom > zoom.minZoom)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ZoomBar(
              value: zoom.zoom,
              min: zoom.minZoom,
              max: zoom.maxZoom,
              onChanged: (v) => _act(() => zoom.setZoom(v)),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (torch != null)
              ControlButton(
                label: torch.torchOn ? strings.torchOff : strings.torchOn,
                glyph: torch.torchOn
                    ? ControlGlyph.torchOn
                    : ControlGlyph.torchOff,
                onPressed: () => _act(() => torch.setTorch(on: !torch.torchOn)),
              ),
            if (lens != null && lens.lenses.length > 1)
              ControlButton(
                label: strings.switchCamera,
                glyph: ControlGlyph.switchCamera,
                onPressed: () => _act(() {
                  final i = lens.lenses.indexOf(lens.lens);
                  return lens.selectLens(
                    lens.lenses[(i + 1) % lens.lenses.length],
                  );
                }),
              ),
            if (pick != null)
              ControlButton(
                label: strings.pickImage,
                glyph: ControlGlyph.image,
                onPressed: () => _act(() async {
                  final bytes = await pick();
                  if (bytes != null) {
                    await c.readImage(bytes);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }
}

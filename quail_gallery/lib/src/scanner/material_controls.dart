import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// App-made scanner controls: Material buttons on the controller's
/// capabilities, replacing the package defaults.
final class MaterialControls extends StatefulWidget {
  /// Creates the controls.
  const factory(ScannerController controller, {Key? key}) = MaterialControls._;

  const new _(this.controller, {super.key});

  /// What the controls act on.
  final ScannerController controller;

  @override
  State<MaterialControls> createState() => MaterialControlsState();
}

/// State of [MaterialControls].
final class MaterialControlsState extends State<MaterialControls> {
  Future<void> _act(Future<void> Function() action) async {
    await action();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final torch = widget.controller.torch;
    final zoom = widget.controller.zoom;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (torch != null)
          IconButton.filledTonal(
            tooltip: 'Torch',
            icon: Icon(
              torch.torchOn ? Icons.flashlight_off : Icons.flashlight_on,
            ),
            onPressed: () => _act(() => torch.setTorch(on: !torch.torchOn)),
          ),
        if (zoom != null)
          IconButton.filledTonal(
            tooltip: 'Zoom 2x',
            icon: const Icon(Icons.zoom_in),
            onPressed: () => _act(
              () => zoom.setZoom(zoom.zoom > zoom.minZoom ? zoom.minZoom : 2),
            ),
          ),
      ],
    );
  }
}

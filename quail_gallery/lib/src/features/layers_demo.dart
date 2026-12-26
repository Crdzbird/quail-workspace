import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/layers_demo_state.dart';

/// A colour-layered code with three payloads, read back on request in
/// colour and in grey.
final class LayersDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = LayersDemo._;

  const new _({super.key});

  @override
  State<LayersDemo> createState() => LayersDemoState();
}

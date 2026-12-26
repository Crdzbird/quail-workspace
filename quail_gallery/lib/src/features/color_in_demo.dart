import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/color_in_demo_state.dart';

/// A colouring page beside the same page coloured in with three cells
/// missed, and a button that checks the coloured page.
final class ColorInDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = ColorInDemo._;

  const new _({super.key});

  @override
  State<ColorInDemo> createState() => ColorInDemoState();
}

import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/diff_demo_state.dart';

/// Two printings of a menu code with the changed modules highlighted,
/// and a print-proof check that finds misprinted modules in a photo.
final class DiffDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = DiffDemo._;

  const new _({super.key});

  @override
  State<DiffDemo> createState() => DiffDemoState();
}

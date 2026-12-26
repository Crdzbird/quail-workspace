import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/anywhere_demo_state.dart';

/// Reads codes from images pasted into or dropped onto the page (web), or
/// from a sample image.
final class AnywhereDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = AnywhereDemo._;

  const new _({super.key});

  @override
  State<AnywhereDemo> createState() => AnywhereDemoState();
}

import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/craft_demo_state.dart';

/// A code planned as toy bricks, cross-stitch and game blocks, each shown
/// as it looks built, with the parts list and a button that reads the
/// built views back.
final class CraftDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = CraftDemo._;

  const new _({super.key});

  @override
  State<CraftDemo> createState() => CraftDemoState();
}

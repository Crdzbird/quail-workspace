import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/tiling_demo_state.dart';

/// A brick-tiled wallpaper of three codes, and a button that reads random
/// turned crops of it.
final class TilingDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = TilingDemo._;

  const new _({super.key});

  @override
  State<TilingDemo> createState() => TilingDemoState();
}

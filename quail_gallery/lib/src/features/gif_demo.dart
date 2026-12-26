import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/gif_demo_state.dart';

/// Records a code's reveal as an animated GIF when asked.
final class GifDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = GifDemo._;

  const new _({super.key});

  @override
  State<GifDemo> createState() => GifDemoState();
}

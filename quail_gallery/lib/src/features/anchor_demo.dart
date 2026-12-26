import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/anchor_demo_state.dart';

/// A code that tilts and slides as if a phone moved around it, with a
/// card pinned onto it by the same perspective matrix an anchored overlay
/// builds from a read code's corners.
final class AnchorDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = AnchorDemo._;

  const new _({super.key});

  @override
  State<AnchorDemo> createState() => AnchorDemoState();
}

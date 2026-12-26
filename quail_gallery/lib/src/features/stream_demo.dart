import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/stream_demo_state.dart';

/// Sends a small file as a looping stream of codes when asked, and runs a
/// simulated camera that reads rendered frames, a third of them lost.
final class StreamDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = StreamDemo._;

  const new _({super.key});

  @override
  State<StreamDemo> createState() => StreamDemoState();
}

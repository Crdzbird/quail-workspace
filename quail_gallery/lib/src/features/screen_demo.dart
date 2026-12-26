import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/screen_demo_state.dart';

/// An invisible screen code: flat grey until flickering is started, and a
/// simulated camera that reads it with a short exposure.
final class ScreenDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = ScreenDemo._;

  const new _({super.key});

  @override
  State<ScreenDemo> createState() => ScreenDemoState();
}

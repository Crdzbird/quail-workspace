import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/simulate_demo_state.dart';

/// Runs the scan simulator on a plain and a styled code when asked, and
/// shows how far each condition can go.
final class SimulateDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = SimulateDemo._;

  const new _({super.key});

  @override
  State<SimulateDemo> createState() => SimulateDemoState();
}

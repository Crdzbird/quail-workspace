import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/batch_demo_state.dart';

/// Reads a sheet of rendered codes, repeats included, into a batch and
/// shows the list and its CSV.
final class BatchDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = BatchDemo._;

  const new _({super.key});

  @override
  State<BatchDemo> createState() => BatchDemoState();
}

import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/restore_demo_state.dart';

/// A photo of a damaged code that still reads, and a button that
/// rebuilds the clean original from it and compares the two.
final class RestoreDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = RestoreDemo._;

  const new _({super.key});

  @override
  State<RestoreDemo> createState() => RestoreDemoState();
}

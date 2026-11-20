import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/scanner/scanner_demo_state.dart';

/// The camera scanner in four set-ups over one controller.
final class ScannerDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = ScannerDemo._;

  const new _({super.key});

  @override
  State<ScannerDemo> createState() => ScannerDemoState();
}

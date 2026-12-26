import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/export_demo_state.dart';

/// Exports a styled code with a logo to SVG and PDF when asked.
final class ExportDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = ExportDemo._;

  const new _({super.key});

  @override
  State<ExportDemo> createState() => ExportDemoState();
}

import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/watermark_demo_state.dart';

/// A code with a hidden watermark, read back on request beside what an
/// ordinary read of the same code reports.
final class WatermarkDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = WatermarkDemo._;

  const new _({super.key});

  @override
  State<WatermarkDemo> createState() => WatermarkDemoState();
}

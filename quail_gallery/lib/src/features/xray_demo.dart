import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/xray_demo_state.dart';

/// The X-ray of a version 7 code with switches for the codeword order
/// and the mask.
final class XrayDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = XrayDemo._;

  const new _({super.key});

  @override
  State<XrayDemo> createState() => XrayDemoState();
}

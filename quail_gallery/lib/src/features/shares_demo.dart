import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/shares_demo_state.dart';

/// A message split into five share codes, any three of which restore it:
/// tap cards to pick them.
final class SharesDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = SharesDemo._;

  const new _({super.key});

  @override
  State<SharesDemo> createState() => SharesDemoState();
}

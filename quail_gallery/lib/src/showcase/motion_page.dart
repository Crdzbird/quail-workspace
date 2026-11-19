import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/showcase/motion_page_state.dart';

/// Reveal effects, an always-scannable breathing code, and payload, shape
/// and colour morphs (R8).
final class MotionPage extends StatefulWidget {
  /// Creates the page.
  const factory({Key? key}) = MotionPage._;

  const new _({super.key});

  @override
  State<MotionPage> createState() => MotionPageState();
}

/// The motion page.
Widget motionPage() => const MotionPage();

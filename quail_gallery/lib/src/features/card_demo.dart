import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/card_demo_state.dart';

/// The phone test card as printed, and buttons that scan it with a
/// simulated good, fair or poor phone and show the limits found.
final class CardDemo extends StatefulWidget {
  /// Creates the demo.
  const factory({Key? key}) = CardDemo._;

  const new _({super.key});

  @override
  State<CardDemo> createState() => CardDemoState();
}

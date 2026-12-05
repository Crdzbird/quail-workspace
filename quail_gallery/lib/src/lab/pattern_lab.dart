import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/lab/pattern_lab_state.dart';

/// Every pattern option with every outline, eye, decoration, colour and
/// logo setting, the code drawn live with its badge and its Dart call.
final class PatternLab extends StatefulWidget {
  /// Creates the lab.
  const factory({Key? key}) = PatternLab._;

  const new _({super.key});

  @override
  State<PatternLab> createState() => PatternLabState();
}

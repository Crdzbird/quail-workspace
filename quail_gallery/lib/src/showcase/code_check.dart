import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check_state.dart';

/// The scannability analyzer's badge for [code] drawn at [size] logical
/// pixels, with a Verify action that paints the code and reads it back
/// (R6, ADR 0022).
final class CodeCheck extends StatefulWidget {
  /// Creates the badge.
  const factory({required QuailCode code, double size, Key? key}) = CodeCheck._;

  const new _({required this.code, this.size = 150, super.key});

  /// The code being judged.
  final QuailCode code;

  /// The drawn size, in logical pixels.
  final double size;

  @override
  State<CodeCheck> createState() => CodeCheckState();
}

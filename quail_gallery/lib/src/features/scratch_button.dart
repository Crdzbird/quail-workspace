import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/scratch_button_state.dart';

/// Runs `scratchTest` on [code] when pressed and shows the result.
final class ScratchButton extends StatefulWidget {
  /// Creates the button for [code] of [text].
  const factory(QrCode code, String text, {Key? key}) = ScratchButton._;

  const new _(this.code, this.text, {super.key});

  /// The code to scratch.
  final QrCode code;

  /// Its payload.
  final String text;

  @override
  State<ScratchButton> createState() => ScratchButtonState();
}

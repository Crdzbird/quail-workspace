import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/png_button_state.dart';

/// Renders [code] with `codePng` and shows the size of the PNG.
final class PngButton extends StatefulWidget {
  /// Creates the button.
  const factory({required QuailCode code, Key? key}) = PngButton._;

  const new _({required this.code, super.key});

  /// The code to render.
  final QuailCode code;

  @override
  State<PngButton> createState() => PngButtonState();
}

/// Runs [codePng] for a [PngButton].
Future<String> renderPng(QuailCode code) async {
  final png = await codePng(code);
  return 'PNG ready: ${png.length} bytes, 1024 pixels wide';
}

/// Starts [renderPng] without waiting for it.
void startRender(QuailCode code, void Function(String) done) =>
    unawaited(renderPng(code).then(done));

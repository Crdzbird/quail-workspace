import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

/// A code with a caption and its scannability badge, for the gallery
/// grids, drawn [size] logical pixels wide.
Widget labelledCode(String label, QuailCode code, {double size = 150}) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: size, height: size, child: code),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 11)),
      CodeCheck(code: code, size: size),
    ],
  );
}

/// A wrapping grid of [children] with padding.
Widget codeGrid(List<Widget> children) {
  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Wrap(spacing: 16, runSpacing: 16, children: children),
  );
}

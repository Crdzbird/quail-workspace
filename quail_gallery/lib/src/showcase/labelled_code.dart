import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';

/// A code with a caption and its scannability badge, for the gallery
/// grids.
Widget labelledCode(String label, QuailCode code) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: 150, height: 150, child: code),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 11)),
      CodeCheck(code: code),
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

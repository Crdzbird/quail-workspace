import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

Widget _tile((String, ui.Image) item, double height) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    RawImage(image: item.$2, height: height, filterQuality: FilterQuality.none),
    const SizedBox(height: 4),
    Text(item.$1, style: const TextStyle(fontSize: 12)),
  ],
);

/// Captioned images, [height] tall, side by side once [images] is ready.
Widget imageStrip(
  Future<List<(String, ui.Image)>> images, {
  double height = 160,
}) => FutureBuilder<List<(String, ui.Image)>>(
  future: images,
  builder: (_, s) => switch (s.data) {
    final items? => Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [for (final item in items) _tile(item, height)],
    ),
    null => SizedBox(height: height + 20),
  },
);

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/layers_demo.dart';

const List<String> _texts = [
  'https://pub.dev/packages/quail',
  'Layer two: hidden in blue chroma',
  'Layer three: hidden in red chroma',
];

/// State of [LayersDemo].
final class LayersDemoState extends State<LayersDemo> {
  final QrColorLayers _layers = colorLayers(_texts[0], _texts[1], _texts[2]);
  List<String>? _lines;

  void _read() {
    final r = _layers.rasterize(4);
    final photo = FrameView(
      pixels: r.rgba,
      width: r.width,
      height: r.width,
      format: QrPixelFormat.rgba8888,
    );
    final layers = readColorLayers(photo);
    final luma = Uint8List.fromList([
      for (var i = 0; i < r.width * r.width; i++)
        (r.rgba[4 * i] * 77 +
                r.rgba[4 * i + 1] * 150 +
                r.rgba[4 * i + 2] * 29) >>
            8,
    ]);
    final gray = readColorLayers(
      FrameView(pixels: luma, width: r.width, height: r.width),
    );
    setState(
      () => _lines = [
        for (final (i, t) in layers.indexed) 'layer ${i + 1}: ${t ?? 'none'}',
        'a grey scanner reads: ${gray.whereType<String>().join(', ')}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SizedBox.square(dimension: 200, child: QuailColorLayers(layers: _layers)),
      SizedBox(
        width: 320,
        child: switch (_lines) {
          final lines? => Text(lines.join('\n')),
          null => TextButton(
            onPressed: _read,
            child: const Text('Read the three layers'),
          ),
        },
      ),
    ],
  );
}
